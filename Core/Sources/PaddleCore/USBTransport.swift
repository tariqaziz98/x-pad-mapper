import Foundation
import IOKit
import IOUSBHost
import os

/// Opens the controller's interface 0 directly through IOUSBHost.
///
/// - `.direct` needs no privileges but only works if macOS's own driver lets go.
/// - `.capture` takes the device from that driver, which macOS allows only for root.
///   Closing gives the controller back to macOS.
public final class USBTransport: FrameTransport, @unchecked Sendable {
    public enum Mode: Sendable { case direct, capture }

    public static let vendorID = 0x045E
    public static let productIDs = [0x0B00, 0x0B22]

    private static let log = Logger(subsystem: "local.paddlemapper", category: "usb")
    private let mode: Mode
    private let queue = DispatchQueue(label: "paddlemapper.usb")
    private let events = DispatchQueue(label: "paddlemapper.usb.events")
    private var device: IOUSBHostDevice?
    private var interface: IOUSBHostInterface?
    private var input: IOUSBHostPipe?
    private var output: IOUSBHostPipe?
    private var handler: (@Sendable (TransportEvent) -> Void)?
    private var filter = InputFilter()
    private var readErrors = 0

    public init(mode: Mode) { self.mode = mode }

    // MARK: Finding

    static func findDevice() -> io_service_t? {
        for pid in productIDs {
            let match = IOServiceMatching("IOUSBHostDevice") as NSMutableDictionary
            match["idVendor"] = vendorID
            match["idProduct"] = pid
            let s = IOServiceGetMatchingService(kIOMainPortDefault, match)
            if s != 0 { return s }
        }
        return nil
    }

    public static var isControllerPresent: Bool {
        guard let s = findDevice() else { return false }
        IOObjectRelease(s)
        return true
    }

    private static func property(_ s: io_service_t, _ key: String) -> Any? {
        IORegistryEntryCreateCFProperty(s, key as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue()
    }

    private static func info(_ s: io_service_t) -> ControllerInfo {
        ControllerInfo(
            productID: (property(s, "idProduct") as? NSNumber)?.uint16Value ?? 0,
            release: (property(s, "bcdDevice") as? NSNumber)?.uint16Value ?? 0,
            serial: (property(s, "USB Serial Number") ?? property(s, "kUSBSerialNumberString")) as? String ?? "")
    }

    private static func findInterface(of device: io_service_t) -> io_service_t? {
        var it: io_iterator_t = 0
        guard IORegistryEntryGetChildIterator(device, kIOServicePlane, &it) == KERN_SUCCESS else { return nil }
        defer { IOObjectRelease(it) }
        while case let s = IOIteratorNext(it), s != 0 {
            if IOObjectConformsTo(s, "IOUSBHostInterface") != 0, (property(s, "bInterfaceNumber") as? NSNumber)?.intValue == 0 { return s }
            IOObjectRelease(s)
        }
        return nil
    }

    // MARK: Transport

    public func open(_ handler: @escaping @Sendable (TransportEvent) -> Void) async throws -> ControllerInfo {
        try await onQueue {
            self.handler = handler
            // After a takeover the first claim can fail for good on that handle; starting over helps.
            let attempts = self.mode == .capture ? 3 : 1
            for attempt in 1...attempts {
                guard let service = Self.findDevice() else {
                    // The controller drops off the bus briefly when it changes hands.
                    if attempt > 1, attempt < attempts { usleep(800_000); continue }
                    throw ControllerError.notFound
                }
                defer { IOObjectRelease(service) }
                let info = Self.info(service)
                do {
                    try self.openInterface(service)
                    self.input = try self.interface!.copyPipe(withAddress: 0x82)
                    self.output = try self.interface!.copyPipe(withAddress: 0x02)
                    try self.readNext()
                    Self.log.notice("opened on attempt \(attempt)")
                    return info
                } catch {
                    Self.log.error("attempt \(attempt) failed: \(error.localizedDescription, privacy: .public)")
                    self.tearDown()
                    if attempt == attempts { throw Self.translate(error) }
                    usleep(800_000)
                }
            }
            throw ControllerError.notFound
        }
    }

    private func openInterface(_ service: io_service_t) throws {
        guard mode == .capture else { return try openShared(service) }
        let d = try IOUSBHostDevice(__ioService: service, options: .deviceCapture, queue: nil, interestHandler: nil)
        device = d
        // Keep macOS's driver from attaching again while we use it.
        try d.__configure(withValue: 1, matchInterfaces: false)
        // macOS detaches its driver in the background. Until that is done, the old interface is
        // still listed and still owned, so keep looking for one that opens.
        let start = Date()
        var last: Error = ControllerError.usb("the controller's interface didn't appear.")
        while Date().timeIntervalSince(start) < 2.5 {
            if let found = Self.findInterface(of: service) {
                defer { IOObjectRelease(found) }
                do {
                    interface = try IOUSBHostInterface(__ioService: found, options: [], queue: nil, interestHandler: nil)
                    Self.log.notice("interface claimed after \(Int(Date().timeIntervalSince(start) * 1000)) ms")
                    return
                } catch {
                    last = Self.property(found, "UsbExclusiveOwner") != nil ? ControllerError.heldByMacOS : error
                }
            }
            usleep(50_000)
        }
        throw last
    }

    private func openShared(_ service: io_service_t) throws {
        guard let found = Self.findInterface(of: service) else { throw ControllerError.usb("the controller's interface didn't appear.") }
        defer { IOObjectRelease(found) }
        do {
            interface = try IOUSBHostInterface(__ioService: found, options: [], queue: nil, interestHandler: nil)
        } catch {
            // Ask the current owner to let go; no privileges needed, but it may refuse.
            do {
                interface = try IOUSBHostInterface(__ioService: found, options: .deviceSeize, queue: nil, interestHandler: nil)
            } catch {
                // IOUSBHost reports only a generic internal error here, so ask the registry who has it.
                if Self.property(found, "UsbExclusiveOwner") != nil { throw ControllerError.heldByMacOS }
                throw error
            }
        }
    }

    private static func translate(_ error: Error) -> Error {
        if error is ControllerError { return error }
        let e = error as NSError
        let code = IOReturn(truncatingIfNeeded: e.code)
        if code == kIOReturnExclusiveAccess || code == kIOReturnNotPermitted || code == kIOReturnNotPrivileged || code == kIOReturnBusy {
            return ControllerError.heldByMacOS
        }
        let detail = String(format: "%@ (0x%08X)", e.localizedDescription, UInt32(bitPattern: code))
        return ControllerError.usb(detail)
    }

    private func readNext() throws {
        guard let input else { return }
        let buffer = NSMutableData(length: 64)!
        try input.enqueueIORequest(with: buffer, completionTimeout: 0) { [weak self] status, count in
            guard let self else { return }
            let data = Bytes((buffer as Data).prefix(count))
            self.queue.async { self.finishedRead(status, data) }
        }
    }

    private func finishedRead(_ status: IOReturn, _ data: Bytes) {
        guard input != nil else { return }
        if status == kIOReturnSuccess {
            readErrors = 0
            if filter.shouldForward(data) { deliver(.frame(data)) }
        } else {
            readErrors += 1
            if readErrors > 5 || status == kIOReturnNoDevice || status == kIOReturnNotResponding || status == kIOReturnAborted {
                Self.log.notice("controller lost, status 0x\(String(UInt32(bitPattern: status), radix: 16), privacy: .public)")
                return lost()
            }
            try? input?.clearStall()
        }
        do { try readNext() } catch { lost() }
    }

    private func lost() {
        deliver(.closed("The controller was unplugged."))
        tearDown()
    }

    private func deliver(_ e: TransportEvent) {
        let h = handler
        events.async { h?(e) }
    }

    public func send(_ frame: Bytes) async throws {
        guard FramePolicy.allows(frame) else { throw ControllerError.blockedFrame }
        try await onQueue {
            guard let output = self.output else { throw ControllerError.disconnected }
            let data = NSMutableData(bytes: frame, length: frame.count)
            do {
                try output.__sendIORequest(with: data, bytesTransferred: nil, completionTimeout: 0)
            } catch { throw Self.translate(error) }
        }
    }

    public func close() async {
        _ = try? await onQueue { self.handler = nil; self.tearDown() }
    }

    private func tearDown() {
        input = nil
        output = nil
        interface?.destroy()
        interface = nil
        device?.destroy()   // resets the device and hands it back to macOS
        device = nil
    }

    private func onQueue<T: Sendable>(_ work: @escaping () throws -> T) async throws -> T {
        try await withCheckedThrowingContinuation { c in
            queue.async { c.resume(with: Result { try work() }) }
        }
    }
}
