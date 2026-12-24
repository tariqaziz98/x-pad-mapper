import Foundation

/// What the controller says about its battery. It reports four steps, never a percentage, so the app shows
/// a rough percentage for each step, marked with a ~.
/// Format as read by the Linux driver xone and by SDL: level in bits 0-1, type in 2-3, charging in 4-5.
public struct Battery: Equatable, Sendable {
    public enum Level: Int, Sendable, CaseIterable { case critical, low, medium, full }
    public let level: Level
    public let isCharging: Bool

    public init(level: Level, isCharging: Bool) { self.level = level; self.isCharging = isCharging }

    /// Nil when the controller reports no battery.
    public init?(status: UInt8) {
        guard status >> 2 & 3 != 0, let level = Level(rawValue: Int(status & 3)) else { return nil }
        self.init(level: level, isCharging: status >> 4 & 3 == 1)
    }

    /// Our own estimate for the step.
    public var percent: Int {
        switch level {
        case .critical: 10
        case .low: 30
        case .medium: 70
        case .full: 100
        }
    }
    /// "~70%". Full is a step the controller names itself, so it has no ~.
    public var short: String { level == .full ? "100%" : "~\(percent)%" }
    public var text: String { (level == .full ? "100%" : "about \(percent)%") + (isCharging ? ", charging" : "") }
}
