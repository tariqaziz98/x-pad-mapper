import Foundation

/// A physical control on the controller.
public enum Control: String, CaseIterable, Hashable, Sendable {
    case a, b, x, y, dpadUp, dpadDown, dpadLeft, dpadRight, lb, rb, leftStick, rightStick
    case menu, view, guide, profile, lt, rt, p1, p2, p3, p4

    /// Only visible from the front of the controller.
    public var isOnFront: Bool {
        switch self {
        case .lb, .rb, .lt, .rt, .p1, .p2, .p3, .p4: false
        default: true
        }
    }
    /// Triggers sit behind the bumpers, so they can only be seen from the back.
    public var isTrigger: Bool { self == .lt || self == .rt }
    /// What a paddle has to be set to so that it acts as this control. nil when that isn't possible.
    public var code: ButtonCode? {
        switch self {
        case .a: .a
        case .b: .b
        case .x: .x
        case .y: .y
        case .dpadUp: .dpadUp
        case .dpadDown: .dpadDown
        case .dpadLeft: .dpadLeft
        case .dpadRight: .dpadRight
        case .lb: .lb
        case .rb: .rb
        case .leftStick: .leftStick
        case .rightStick: .rightStick
        case .menu, .view, .guide, .profile, .lt, .rt, .p1, .p2, .p3, .p4: nil
        }
    }
    public var isPaddle: Bool { Self.paddles.contains(self) }
    /// Spoken and shown name.
    public var name: String {
        switch self {
        case .menu: "The Menu button"
        case .view: "The View button"
        case .guide: "The Xbox button"
        case .profile: "The Profile button"
        case .lt: "The left trigger"
        case .rt: "The right trigger"
        default: code?.name ?? rawValue.uppercased()
        }
    }
    static let paddles: [Control] = [.p1, .p2, .p3, .p4]
}

extension Packet {
    private static let first: [(UInt8, Control)] = [(0x04, .menu), (0x08, .view), (0x10, .a), (0x20, .b), (0x40, .x), (0x80, .y)]
    private static let second: [(UInt8, Control)] = [
        (0x01, .dpadUp), (0x02, .dpadDown), (0x04, .dpadLeft), (0x08, .dpadRight),
        (0x10, .lb), (0x20, .rb), (0x40, .leftStick), (0x80, .rightStick),
    ]
    /// Triggers report 0-1023. This counts as pressed.
    private static let triggerPressed = 150

    /// Buttons and triggers held in this report, paddles not included.
    /// In the elite report these are the physical buttons; in the standard one, after the profile's remapping.
    public var buttons: Set<Control>? {
        guard paddles != nil else { return nil }
        var out = Set<Control>()
        for (bit, c) in Self.first where payload[0] & bit != 0 { out.insert(c) }
        for (bit, c) in Self.second where payload[1] & bit != 0 { out.insert(c) }
        if Int(payload[2]) | Int(payload[3]) << 8 > Self.triggerPressed { out.insert(.lt) }
        if Int(payload[4]) | Int(payload[5]) << 8 > Self.triggerPressed { out.insert(.rt) }
        return out
    }

    /// The Xbox button has a report of its own.
    public var guidePressed: Bool? {
        guard cmd == GIP.guide, let b = payload.first else { return nil }
        return b & 0x03 != 0
    }
}

/// Where both sticks are, for showing on screen: x to the right, y up, each -1 to 1.
public struct Sticks: Equatable, Sendable {
    public var left, right: SIMD2<Float>
    public init(left: SIMD2<Float> = .zero, right: SIMD2<Float> = .zero) { self.left = left; self.right = right }
    public static let rest = Sticks()

    /// Real sticks never rest exactly in the middle, so small offsets count as none.
    static let slack: Float = 0.12
    /// Steps from the middle to the edge. Coarse enough to drop jitter, fine enough to look smooth.
    static let steps: Float = 48

    static func position(_ x: Int16, _ y: Int16) -> SIMD2<Float> {
        let v = SIMD2(Float(x), Float(y)) / 32767
        let length = (v * v).sum().squareRoot()
        guard length > slack else { return .zero }
        return (v / length * (min(length, 1) - slack) / (1 - slack) * steps).rounded(.toNearestOrAwayFromZero) / steps
    }
}

extension Packet {
    public var sticks: Sticks? {
        guard paddles != nil else { return nil }
        func v(_ i: Int) -> Int16 { Int16(bitPattern: UInt16(payload[i]) | UInt16(payload[i + 1]) << 8) }
        return Sticks(left: Sticks.position(v(6), v(8)), right: Sticks.position(v(10), v(12)))
    }
}
