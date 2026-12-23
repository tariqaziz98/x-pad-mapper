import Foundation

/// Watches for one sequence of presses, in order and without long pauses.
public struct Combo {
    public static let party: [Control] = [.rb, .rt, .lb, .a] + [.dpadLeft, .dpadDown, .dpadRight, .dpadUp, .dpadLeft, .dpadDown, .dpadRight, .dpadUp]
    static let pause: TimeInterval = 2.5

    private let steps: [Control]
    private var done = 0
    private var last: TimeInterval = 0
    public init(_ steps: [Control] = Combo.party) { self.steps = steps }

    /// True when this press completes the sequence.
    public mutating func press(_ c: Control, at now: TimeInterval) -> Bool {
        if now - last > Self.pause { done = 0 }
        if c == steps[done] { done += 1 }
        else if done > 0, c == steps[done - 1] { return false }     // a trigger can flicker around its threshold
        else { done = c == steps[0] ? 1 : 0 }
        last = now
        guard done == steps.count else { return false }
        done = 0
        return true
    }
}
