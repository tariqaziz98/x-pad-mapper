// Wire format for the Elite Series 2 configuration protocol.
// Derived from the notes and captures in xbelite2-configurator (MIT, (c) 2026 James Boehmer);
// see THIRD_PARTY.md. This file does no I/O.
import Foundation

public typealias Bytes = [UInt8]

/// What a paddle can act as. Raw values are the controller's own output codes.
public enum ButtonCode: UInt8, CaseIterable, Codable, Sendable {
    case off = 0x00
    case a = 0x04, b, x, y
    case dpadUp = 0x08, dpadDown, dpadLeft, dpadRight
    case lb = 0x0C, rb, leftStick, rightStick

    /// Spoken and listed name.
    public var name: String {
        switch self {
        case .off: "Off"
        case .a: "A"
        case .b: "B"
        case .x: "X"
        case .y: "Y"
        case .dpadUp: "D-pad up"
        case .dpadDown: "D-pad down"
        case .dpadLeft: "D-pad left"
        case .dpadRight: "D-pad right"
        case .lb: "LB"
        case .rb: "RB"
        case .leftStick: "Left stick click"
        case .rightStick: "Right stick click"
        }
    }

    /// Label beside a paddle. A, B, X and Y have none: their picture is the letter.
    public var label: String? {
        switch self {
        case .a, .b, .x, .y: nil
        case .leftStick: "Left stick"
        case .rightStick: "Right stick"
        default: name
        }
    }
    /// For VoiceOver, where a single letter is easy to miss.
    public var spokenName: String { label == nil ? "\(name) button" : name }
}

public struct RGB: Hashable, Codable, Sendable {
    public var r, g, b: UInt8
    public init(_ r: UInt8, _ g: UInt8, _ b: UInt8) { self.r = r; self.g = g; self.b = b }

    /// Where the color sits in the rainbow, 0 to 1. Nil for white, gray and black.
    public var hue: Double? {
        let (r, g, b) = (Double(r), Double(g), Double(b)), hi = max(r, g, b), d = hi - min(r, g, b)
        guard d > 0 else { return nil }
        let h = hi == r ? (g - b) / d : hi == g ? 2 + (b - r) / d : 4 + (r - g) / d
        return (h < 0 ? h + 6 : h) / 6
    }
    /// The strongest color at that place.
    public init(hue: Double) {
        func f(_ n: Double) -> UInt8 {
            let k = (n + hue * 6).truncatingRemainder(dividingBy: 6)
            return UInt8((255 * (1 - max(0, min(k, 4 - k, 1)))).rounded())
        }
        self.init(f(5), f(3), f(1))
    }

    /// Accepts "#70FF5D" or "70ff5d".
    public init?(hex: String) {
        var s = hex.trimmingCharacters(in: .whitespaces)
        if s.hasPrefix("#") { s.removeFirst() }
        guard s.count == 6, s.allSatisfy({ $0.isASCII && $0.isHexDigit }), let v = UInt32(s, radix: 16) else { return nil }
        self.init(UInt8(v >> 16), UInt8(v >> 8 & 0xFF), UInt8(v & 0xFF))
    }

    /// How this color looks at a brightness of 0-100. The curve is fitted to a capture of Microsoft's app,
    /// which previewed #FF6D20 as #4F2109 at 45.
    public func dimmed(to brightness: Int) -> RGB {
        let k = pow(Double(min(max(brightness, 0), 100)) / 100, 1.47)
        func f(_ v: UInt8) -> UInt8 { UInt8((Double(v) * k).rounded(.down)) }
        return RGB(f(r), f(g), f(b))
    }

    public var hex: String { String(format: "#%02X%02X%02X", r, g, b) }
}

public enum GIP {
    public static let ack: UInt8 = 0x01
    public static let hello: UInt8 = 0x02
    public static let status: UInt8 = 0x03
    public static let power: UInt8 = 0x05
    public static let guide: UInt8 = 0x07
    public static let eliteInput: UInt8 = 0x0C
    public static let light: UInt8 = 0x0E
    public static let input: UInt8 = 0x20
    public static let config: UInt8 = 0x4D

    public static let flagSystem: UInt8 = 0x20
    public static let flagNeedsAck: UInt8 = 0x10

    public static let opWrite: UInt8 = 0x01
    public static let opRead: UInt8 = 0x02
    public static let opCommit: UInt8 = 0x03
    public static let opInit: UInt8 = 0x07

    public static func frame(_ cmd: UInt8, _ flags: UInt8, _ seq: UInt8, _ payload: Bytes) -> Bytes {
        precondition(payload.count <= 0x7F)
        return [cmd, flags, seq, UInt8(payload.count)] + payload
    }

    static func configFrame(_ seq: UInt8, _ payload: Bytes) -> Bytes { frame(config, flagNeedsAck, seq, payload) }

    public static func read(_ seq: UInt8, page: UInt8) -> Bytes {
        configFrame(seq, [opRead, page, UInt8(Page.size(page))])
    }
    public static func write(_ seq: UInt8, page: UInt8, data: Bytes) -> Bytes {
        precondition(data.count == Page.size(page))
        return configFrame(seq, [opWrite, page, UInt8(data.count)] + data)
    }
    /// Unlocks before writes and stores after them.
    public static func commit(_ seq: UInt8) -> Bytes { configFrame(seq, [opCommit]) }
    /// Reloads profiles and turns on the extended input reports.
    public static func initialize(_ seq: UInt8) -> Bytes { configFrame(seq, [opInit, 0x00]) }
    public static func powerOn(_ seq: UInt8) -> Bytes { frame(power, flagSystem, seq, [0x00]) }
    /// Sent by the Linux driver to a controller last used over Bluetooth. The odd length byte is intentional.
    public static func leaveBluetooth(_ seq: UInt8) -> Bytes { [power, flagSystem, seq, 0x0F, 0x06] }
    /// Shows a color without storing it.
    public static func preview(_ seq: UInt8, _ c: RGB) -> Bytes { frame(light, 0, seq, [0, 0, c.r, c.g, c.b]) }
    /// Returns the light to the stored color.
    public static func endPreview(_ seq: UInt8) -> Bytes { frame(light, 0, seq, [1, 0, 0, 0, 0]) }

    public static func ackFor(_ p: Packet) -> Bytes {
        frame(ack, flagSystem, p.seq, [0, p.cmd, p.flags & flagSystem, p.length, 0, 0, 0, 0, 0])
    }
}

public struct Packet: Equatable, Sendable {
    public let cmd, flags, seq, length: UInt8
    public let payload: Bytes

    public init?(_ data: Bytes) {
        guard data.count >= 4 else { return nil }
        cmd = data[0]; flags = data[1]; seq = data[2]; length = data[3]
        payload = Bytes(data[4..<min(data.count, 4 + Int(data[3]))])
    }

    public var needsAck: Bool { flags & GIP.flagNeedsAck != 0 }

    /// Raw paddle bits, P1 = bit 0 ... P4 = bit 3. Present in both input reports.
    public var paddles: UInt8? {
        // Firmware messages share the elite report's number but carry the system flag.
        guard cmd == GIP.input || (cmd == GIP.eliteInput && flags & GIP.flagSystem == 0 && payload.count < 40), payload.count >= 15 else { return nil }
        return payload[14] & 0x0F
    }

    /// The controller sends this by itself, now and then.
    public var status: UInt8? { cmd == GIP.status && flags & GIP.flagSystem != 0 ? payload.first : nil }

    /// 0 = default profile (no light), 1-3 = custom profiles.
    public var activeProfile: Int? {
        guard cmd == GIP.eliteInput, payload.count >= 16, payload.count < 40, payload[15] <= 3 else { return nil }
        return Int(payload[15])
    }

    /// Replies carry the controller's own sequence number, so match on op and page.
    func answers(_ request: Bytes) -> Bool {
        guard request.count >= 5, cmd == GIP.config, request[0] == cmd, let op = payload.first, op == request[4] else { return false }
        if op == GIP.opRead || op == GIP.opWrite { return payload.count >= 3 && payload[2] == request[5] }
        return true
    }
}

public enum Page {
    public static let mapSize = 56
    public static let curveSize = 43
    public static let all: [UInt8] = Array(0x20...0x2B)

    public static func size(_ page: UInt8) -> Int { page % 2 == 0 ? mapSize : curveSize }
    public static func map(_ profile: Int) -> UInt8 { UInt8(0x20 + 2 * (profile - 1)) }
    public static func shiftMap(_ profile: Int) -> UInt8 { map(profile) + 6 }
    /// The order Microsoft's app writes a profile in.
    public static func writeOrder(_ profile: Int) -> [UInt8] {
        let m = map(profile)
        return [m, m + 6, m + 1, m + 7]
    }
}
