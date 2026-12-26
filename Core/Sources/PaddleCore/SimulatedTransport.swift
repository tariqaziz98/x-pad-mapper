import Foundation

/// A pretend controller that speaks the real byte protocol. Used by the tests and the sample mode.
public final class SimulatedTransport: FrameTransport, @unchecked Sendable {
    /// Pages read from a real Elite Series 2 (from xbelite2-configurator's fixture, MIT).
    public static let samplePages: [UInt8: Bytes] = {
        let head = "0405060708090a0b0c0d0e0f000000000000000000000064646464ff00ff000000ff00ff00000064"
        let curve = "2b2b7f7fbfbf2b2b7f7fbfbf2b2b7f7fbfbf2b2b7f7fbfbf" + String(repeating: "00", count: 18)
        func map(_ flag: String, _ paddles: String, _ color: String) -> Bytes { bytes(flag + paddles + head + color + "30300000000000") }
        var p: [UInt8: Bytes] = [
            0x20: map("11", "07050604", "0070ff5d"),
            0x26: map("11", "05070406", "0070ff5d"),
        ]
        for page in [0x22, 0x24, 0x28, 0x2A] as [UInt8] { p[page] = map("10", "05070406", "ff000000") }
        for page in Page.all where page % 2 == 1 { p[page] = bytes((page == 0x21 || page == 0x27 ? "11" : "10") + curve) }
        return p
    }()

    static func bytes(_ s: String) -> Bytes {
        let c = Array(s)
        return stride(from: 0, to: c.count, by: 2).map { UInt8(String(c[$0...$0 + 1]), radix: 16)! }
    }

    public struct Faults: Sendable {
        public init() {}
        public var silent = false
        /// Never finish letting go, like a stuck cable.
        public var neverCloses = false
        public var ignoreInits = 0
        public var ignoreReads = 0
        public var eliteReportHasNoButtons = false
        public var openError: ControllerError?
        /// Stop answering writes after this many.
        public var writesBeforeSilence: Int?
        /// Quietly fail to store this page, this many times.
        public var dropWrites: (page: UInt8, times: Int)?
    }

    private let lock = NSLock()
    private var handler: (@Sendable (TransportEvent) -> Void)?
    private var working: [UInt8: Bytes]
    private var flash: [UInt8: Bytes]
    private var profile = 1
    private var paddles: UInt8 = 0
    private var buttons: (UInt8, UInt8) = (0, 0)
    private var trigger: UInt16 = 0
    private var rightPull: UInt16 = 0
    private var stickBytes = Bytes(repeating: 0, count: 8)
    private var unlocked = false
    private var seq: UInt8 = 100
    private var _faults: Faults
    private var _sent: [Bytes] = []
    private var _light: RGB?
    private let info: ControllerInfo

    public init(pages: [UInt8: Bytes] = samplePages, firmware: UInt16 = 0x0517, serial: String = "SAMPLE", faults: Faults = .init()) {
        working = pages; flash = pages; _faults = faults
        info = ControllerInfo(productID: 0x0B00, release: firmware, serial: serial)
    }

    // Inspection and control
    public var faults: Faults { get { lock.withLock { _faults } } set { lock.withLock { _faults = newValue } } }
    public var sent: [Bytes] { lock.withLock { _sent } }
    public var previewedLight: RGB? { lock.withLock { _light } }
    /// What survives unplugging.
    public var storedPages: [UInt8: Bytes] { lock.withLock { flash } }
    public func editElsewhere(_ page: UInt8, _ change: (inout Bytes) -> Void) {
        lock.withLock { change(&working[page]!); flash = working }
    }
    public func pressProfileButton(to p: Int) { lock.withLock { profile = p }; report() }
    public func setPaddles(_ bits: UInt8) { lock.withLock { paddles = bits }; report() }
    /// Raw button bytes as in the input report, and how far the left trigger is pulled (0-1023).
    public func setButtons(_ first: UInt8, _ second: UInt8, leftTrigger: UInt16 = 0, rightTrigger: UInt16 = 0) {
        lock.withLock { buttons = (first, second); trigger = leftTrigger; rightPull = rightTrigger }
        report()
    }
    /// Stick positions, -1 to 1: left x, left y, right x, right y.
    public func setSticks(_ lx: Double, _ ly: Double, _ rx: Double, _ ry: Double) {
        let raw = [lx, ly, rx, ry].flatMap { v -> Bytes in let i = UInt16(bitPattern: Int16(v * 32767)); return [UInt8(i & 0xFF), UInt8(i >> 8)] }
        lock.withLock { stickBytes = raw }
        report()
    }
    /// Raw status byte. 0x9B: full, rechargeable, charging.
    public func setStatus(_ status: UInt8) { lock.withLock { handler }?(.frame(GIP.frame(GIP.status, GIP.flagSystem, 1, [status, 0, 0, 0]))) }
    public func setGuide(_ down: Bool) {
        lock.withLock { handler }?(.frame(GIP.frame(GIP.guide, GIP.flagSystem | GIP.flagNeedsAck, 1, [down ? 1 : 0, 0x5B])))
    }
    public func unplug() { lock.withLock { handler }?(.closed("The controller was unplugged.")) }

    private func report() {
        let (bits, p, h, b, t, r, s) = lock.withLock { (paddles, UInt8(profile), handler, buttons, trigger, rightPull, stickBytes) }
        func controls(_ first: UInt8) -> Bytes { [first, b.1, UInt8(t & 0xFF), UInt8(t >> 8), UInt8(r & 0xFF), UInt8(r >> 8)] + s }
        let bare = lock.withLock { _faults.eliteReportHasNoButtons }
        let elite = (bare ? Bytes(repeating: 0, count: 14) : controls(b.0)) + [bits, p, 0x0A]
        // Like the real one, the standard report shows a paddle as the button it is mapped to (here: X).
        h?(.frame(GIP.frame(GIP.input, 0, 1, controls(bits == 0 ? b.0 : b.0 | 0x40) + [bits] + Bytes(repeating: 0, count: 32))))
        h?(.frame(GIP.frame(GIP.eliteInput, 0, 1, elite)))
    }

    // Transport
    public func open(_ handler: @escaping @Sendable (TransportEvent) -> Void) async throws -> ControllerInfo {
        if let e = faults.openError { throw e }
        lock.withLock { self.handler = handler }
        return info
    }

    public func close() async {
        if faults.neverCloses { await withUnsafeContinuation { (_: UnsafeContinuation<Void, Never>) in } }
        lock.withLock { handler = nil; _light = nil; _closes += 1 }
    }
    private var _closes = 0
    /// How often the session let go of the controller.
    public var closes: Int { lock.withLock { _closes } }

    public func send(_ f: Bytes) async throws {
        guard FramePolicy.allows(f) else { throw ControllerError.blockedFrame }
        let (reply, announce): (Bytes?, Bool) = lock.withLock {
            _sent.append(f)
            guard !_faults.silent, handler != nil else { return (nil, false) }
            let p = Bytes(f[4...])
            if f[0] == GIP.light { _light = p[0] == 0 ? RGB(p[2], p[3], p[4]) : nil; return (nil, false) }
            guard f[0] == GIP.config else { return (nil, false) }
            let active = Page.map(profile == 0 ? 1 : profile)
            switch p[0] {
            case GIP.opInit:
                if _faults.ignoreInits > 0 { _faults.ignoreInits -= 1; return (nil, false) }
                return (answer(0, [GIP.opInit, 0]), true)
            case GIP.opCommit:
                unlocked = true
                flash = working
                return (answer(0, [GIP.opCommit, 0x80, active]), false)
            case GIP.opRead:
                if _faults.ignoreReads > 0 { _faults.ignoreReads -= 1; return (nil, false) }
                return (answer(GIP.flagNeedsAck, [GIP.opRead, 0, p[1], p[2]] + working[p[1]]!), false)
            default:
                if let n = _faults.writesBeforeSilence {
                    if n == 0 { return (nil, false) }
                    _faults.writesBeforeSilence = n - 1
                }
                if let d = _faults.dropWrites, d.page == p[1], d.times > 0 {
                    _faults.dropWrites = (d.page, d.times - 1)
                } else if unlocked {
                    working[p[1]] = Bytes(p[3...])
                }
                return (answer(0, [GIP.opWrite, 0, p[1]]), false)
            }
        }
        if let reply { lock.withLock { handler }?(.frame(reply)) }
        if announce { report(); setStatus(0x9A) }
    }

    private func answer(_ flags: UInt8, _ payload: Bytes) -> Bytes {
        seq = seq == 255 ? 1 : seq + 1
        return GIP.frame(GIP.config, flags, seq, payload)
    }
}
