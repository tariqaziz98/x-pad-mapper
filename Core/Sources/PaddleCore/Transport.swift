import Foundation

public struct ControllerInfo: Codable, Equatable, Sendable {
    public var productID: UInt16
    /// USB release number: major in the high byte, minor in the low byte.
    public var release: UInt16
    public var serial: String
    public init(productID: UInt16, release: UInt16, serial: String) {
        self.productID = productID; self.release = release; self.serial = serial
    }

    public var firmware: String { "\(release >> 8).\(release & 0xFF)" }

    /// 5.11 introduced the current report format; 5.24 is the newest release the protocol was checked on.
    public static let knownFirmware: ClosedRange<UInt16> = 0x050B...0x0518
    public var isFirmwareKnown: Bool { Self.knownFirmware.contains(release) }
}

public enum TransportEvent: Sendable {
    case frame(Bytes)
    case closed(String)
}

public protocol FrameTransport: AnyObject, Sendable {
    /// Opens the controller. Events are delivered in order until `.closed`.
    func open(_ handler: @escaping @Sendable (TransportEvent) -> Void) async throws -> ControllerInfo
    func send(_ frame: Bytes) async throws
    func close() async
}

public enum ControllerError: LocalizedError, Equatable {
    case notFound
    case heldByMacOS
    case usb(String)
    /// Already worded by the helper.
    case helper(String)
    case blockedFrame
    case noAnswer
    case disconnected
    case unfamiliar(String)
    case unknownFirmware(String)
    case changedElsewhere(Int)
    case noBackup
    case saveFailed(profile: Int, reason: String, rolledBack: Bool)

    public var errorDescription: String? {
        switch self {
        case .notFound: "No Elite Series 2 found over USB."
        case .heldByMacOS: "macOS is holding the controller, so this app can't open it on its own."
        case .usb(let s): "USB problem: \(s)"
        case .helper(let s): s
        case .blockedFrame: "The app blocked a message that isn't on its safe list."
        case .noAnswer: "The controller didn't answer. Unplug it, wait a few seconds, and plug it back in."
        case .disconnected: "The controller was disconnected."
        case .unfamiliar(let s): "The controller's data isn't in the format this app knows (\(s)). Nothing was written."
        case .unknownFirmware(let v): "Firmware \(v) hasn't been checked with this app, so saving is off. Nothing was written."
        case .changedElsewhere(let p): "Profile \(p) changed on the controller since it was read. Nothing was written. Reload and try again."
        case .noBackup: "The original settings couldn't be backed up, so nothing was written."
        case .saveFailed(let p, let r, true): "Profile \(p) wasn't saved: \(r) Its previous settings were put back."
        case .saveFailed(let p, let r, false):
            "Profile \(p) may be partly saved: \(r) Reconnect the controller, then use Restore backup."
        }
    }
}
