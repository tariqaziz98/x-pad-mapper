import SwiftUI

/// Two bursts from the bottom corners that drift down, settle on the lower edge of the window and fade three seconds later.
struct ConfettiView: View {
    let size: CGSize
    let done: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var burst: Burst?
    @State private var start = Date()

    var body: some View {
        TimelineView(.animation(paused: burst == nil)) { timeline in
            Canvas { g, now in burst?.draw(in: g, size: now, at: timeline.date.timeIntervalSince(start)) }
        }
        .task {
            let b = Burst(size: size, still: reduceMotion)
            start = Date(); burst = b
            try? await Task.sleep(for: .seconds(b.end))
            if !Task.isCancelled { done() }
        }
        .allowsHitTesting(false).accessibilityHidden(true)
    }
}

struct Burst {
    struct Piece {
        let delay, x0, vx, vy, drag, sway, swaySpeed, phase, spin, flip: Double
        let width, height, pile: Double
        let round: Bool
        let color: Color
        var landed = 0.0
        var gone: Double { landed + Burst.rest }
    }
    /// How long a piece lies on the ground, and how long it takes to fade.
    static let rest = 3.0, fade = 0.5
    private static let gravity = 620.0
    private static let colors: [Color] = [0x3D8BFF, 0xFF4F6D, 0xFFC93C, 0x35C76F, 0x9B5CFF, 0xFF8A3C, 0x2BC4C4].map {
        Color(.sRGB, red: Double($0 >> 16 & 255) / 255, green: Double($0 >> 8 & 255) / 255, blue: Double($0 & 255) / 255)
    }
    let size: CGSize
    let pieces: [Piece]
    var end: Double { (pieces.map(\.gone).max() ?? 0) + Self.fade }

    init(size: CGSize, still: Bool, count: Int = 190) {
        self.size = size
        let w = size.width, h = size.height
        pieces = (0..<count).map { i in
            let left = i % 2 == 0, drag = Double.random(in: 1.9...3.0)
            let x0 = left ? -8 : w + 8, target = Double.random(in: 0.01...0.99) * w
            // With Reduce Motion the pieces simply appear on the ground.
            var p = Piece(delay: still ? 0 : .random(in: 0...0.28), x0: still ? target : x0, vx: still ? 0 : (target - x0) * drag,
                          vy: still ? 0 : Self.speed(toReach: .random(in: 0.45...0.98) * h, drag: drag), drag: drag,
                          sway: still ? 0 : .random(in: 4...16), swaySpeed: .random(in: 1.6...3.4), phase: .random(in: 0...(2 * .pi)),
                          spin: .random(in: -4...4), flip: .random(in: 4...10), width: .random(in: 6...10), height: .random(in: 8...14),
                          pile: .random(in: 2...9), round: i % 5 == 0, color: Self.colors[i % Self.colors.count])
            if !still {
                var a = p.delay + 0.2, b = 60.0
                while Self.rise(p, a) <= 0 { a += 0.02 }
                for _ in 0..<40 { let m = (a + b) / 2; if Self.rise(p, m) > 0 { a = m } else { b = m } }
                p.landed = b
            }
            return p
        }
    }

    /// Height above the ground, with air drag.
    private static func rise(_ p: Piece, _ time: Double) -> Double {
        let t = max(0, time - p.delay), g = gravity
        return (p.vy + g / p.drag) / p.drag * (1 - exp(-p.drag * t)) - g / p.drag * t
    }
    private static func speed(toReach height: Double, drag k: Double) -> Double {
        var a = 0.0, b = 40_000.0
        for _ in 0..<40 { let v = (a + b) / 2; if v / k - gravity / (k * k) * log(1 + k * v / gravity) < height { a = v } else { b = v } }
        return b
    }

    func draw(in g: GraphicsContext, size now: CGSize, at time: Double) {
        let stretch = now.width / max(size.width, 1)
        for p in pieces where time >= p.delay && time < p.gone + Self.fade {
            let t = min(time, p.landed), down = time >= p.landed
            // Swaying fades in after the throw and stops on the ground.
            let air = t - p.delay, sway = p.sway * min(1, air) * sin(p.swaySpeed * air + p.phase)
            let x = (p.x0 + p.vx / p.drag * (1 - exp(-p.drag * air)) + sway) * stretch
            let y = now.height - p.pile - max(0, Self.rise(p, t))
            var c = g
            c.opacity = max(0, 1 - max(0, time - p.gone) / Self.fade)
            c.translateBy(x: x, y: y)
            c.rotate(by: .radians(down ? 0.25 * sin(p.phase) : p.phase + p.spin * air))
            c.scaleBy(x: 1, y: down ? 0.4 : max(0.15, abs(cos(p.flip * air + p.phase))))
            let r = CGRect(x: -p.width / 2, y: -p.height / 2, width: p.width, height: p.round ? p.width : p.height)
            c.fill(p.round ? Path(ellipseIn: r) : Path(roundedRect: r, cornerRadius: 1.5), with: .color(p.color))
        }
    }
}
