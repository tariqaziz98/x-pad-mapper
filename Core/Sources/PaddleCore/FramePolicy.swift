import Foundation

/// The only frames that may ever reach the controller. Enforced where bytes leave for USB,
/// including inside the privileged helper, so nothing can ask it to flash firmware or reset the device.
public enum FramePolicy {
    public static func allows(_ f: Bytes) -> Bool {
        guard f.count >= 5, f.count <= 64 else { return false }
        if f[0] == GIP.power { return f == GIP.powerOn(f[2]) || f == GIP.leaveBluetooth(f[2]) }
        guard f.count == 4 + Int(f[3]) else { return false }
        let p = Bytes(f[4...])
        switch f[0] {
        case GIP.ack:
            return f[1] == GIP.flagSystem && p.count == 9
        case GIP.light:
            return f[1] == 0 && p.count == 5 && p[0] <= 1 && p[1] == 0
        case GIP.config:
            guard f[1] == GIP.flagNeedsAck else { return false }
            switch p[0] {
            case GIP.opCommit: return p.count == 1
            case GIP.opInit: return p == [GIP.opInit, 0]
            case GIP.opRead: return p.count == 3 && Page.all.contains(p[1]) && Int(p[2]) == Page.size(p[1])
            case GIP.opWrite:
                return p.count > 3 && Int(p[2]) == p.count - 3 && Snapshot.problem(page: p[1], data: Bytes(p[3...])) == nil
            default: return false
            }
        default: return false
        }
    }
}

/// Input reports arrive hundreds of times a second. Pass one on only when a button, paddle or the profile changed,
/// or a stick moved a visible step.
public struct InputFilter {
    private var last: [UInt8: Bytes] = [:]
    public init() {}

    public mutating func shouldForward(_ data: Bytes) -> Bool {
        guard let p = Packet(data) else { return false }
        guard p.cmd == GIP.input || p.cmd == GIP.eliteInput, !p.needsAck else { return true }
        let held = p.buttons ?? []
        let bits = Control.allCases.enumerated().reduce(UInt32(0)) { held.contains($1.element) ? $0 | 1 << $1.offset : $0 }
        var key = [p.paddles ?? 0xFF, UInt8(p.activeProfile ?? 0xFF)] + (0..<4).map { UInt8(bits >> ($0 * 8) & 0xFF) }
        let s = p.sticks ?? .rest
        key += [s.left.x, s.left.y, s.right.x, s.right.y].map { UInt8(bitPattern: Int8($0 * Sticks.steps)) }
        defer { last[p.cmd] = key }
        return last[p.cmd] != key
    }
}
