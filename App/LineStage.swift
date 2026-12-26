import LineArt
import PaddleCore
import SwiftUI

/// Where everything sits in the window, title bar included. Measured from the design at 1080 x 652 and 860 x 652.
/// The controller keeps the same distance to the profile tabs above it and the panel below it.
struct Layout: Equatable {
    static let bar: CGFloat = 52, inset: CGFloat = 36, panelHeight: CGFloat = 90
    /// Where the lights under the profile names end.
    static let tabsBottom: CGFloat = 38
    let size: CGSize

    /// Width of the square-ish area the controller is drawn in. It grows with the window, but leaves room for the labels.
    var drawing: CGFloat { max(420, min(520 + (size.width - 860) * 120 / 220, 592 * size.height / 652, 1000)) }
    /// Compared with the size the positions below were measured at.
    var scale: CGFloat { drawing / 640 }
    var center: CGPoint { CGPoint(x: size.width / 2, y: (Self.tabsBottom + panelTop) / 2 + 3.25 * scale) }
    /// Turns the drawing's own coordinates into window points.
    var pointsPerUnit: CGFloat { drawing / 780 }

    var panelTop: CGFloat { size.height - 126 }
    var panelWidth: CGFloat { size.width - 2 * Self.inset }
    var sideTop: CGFloat { center.y + 112 * max(1, scale) }
    var messageBottom: CGFloat { panelTop - 8 }
    var connectTop: CGFloat { size.height - 152 }
    var calloutWidth: CGFloat { min(panelWidth, drawing + 304) }
    var calloutTop: CGFloat { center.y - 90.5 * scale }
    /// Where a paddle's line ends, measured from the middle of the drawing.
    static func spot(_ paddle: Int) -> CGPoint {
        let upper = paddle % 2 == 1
        return CGPoint(x: (upper ? 90 : 102) * (paddle < 3 ? -1 : 1), y: upper ? 10.5 : 51.5)
    }
    func touch(_ paddle: Int) -> CGPoint {
        let s = Self.spot(paddle)
        return CGPoint(x: center.x + s.x * scale, y: center.y + s.y * scale)
    }
}

/// The controller as a line drawing that turns. Pressed and selected parts are filled; nothing on it moves when pressed.
struct LineStage: NSViewRepresentable {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Binding var face: AppModel.Face
    let selectedPaddle: Int?
    /// The light's color and how bright it is, nil for off.
    let light: RGB?
    let brightness: Int
    /// The profile whose lights are on, nil for none.
    let profile: Int?
    let held: Set<Control>
    let interactive: Bool
    let greeting: Bool
    let pick: (Int) -> Void
    /// Hands over the view so stick movement can reach it directly.
    let follow: (StageView) -> Void
    let turning: (Bool) -> Void
    /// The welcome animation is half done.
    let halfway: () -> Void

    func makeNSView(context: Context) -> StageView { let v = StageView(); follow(v); return v }

    func updateNSView(_ v: StageView, context: Context) {
        v.pick = pick
        v.turning = turning
        v.halfway = halfway
        v.turnedByHand = { face = $0 }
        v.interactive = interactive
        v.reduceMotion = reduceMotion
        v.style(.init(palette: scheme.palette, selected: selectedPaddle, light: light, brightness: brightness, profile: profile, held: held))
        if greeting { v.swirl(to: face) } else { v.greeted = false; v.turn(to: face) }
    }
}

final class StageView: NSView {
    struct Style: Equatable {
        var palette: Palette, selected: Int?, light: RGB?, brightness: Int, profile: Int?, held: Set<Control>
    }

    var pick: (Int) -> Void = { _ in }
    var turning: (Bool) -> Void = { _ in }
    var halfway: () -> Void = {}
    var turnedByHand: (AppModel.Face) -> Void = { _ in }
    var interactive = false { didSet { if interactive != oldValue { lean() } } }
    var greeted = false
    var reduceMotion = false

    private let outline = Outline()
    private var rest: [Outline.Drawing] = []
    private let lines = CAShapeLayer(), glow = CAShapeLayer()
    private let dashes = [CAShapeLayer(), CAShapeLayer(), CAShapeLayer()]
    private var fills: [String: CAShapeLayer] = [:], marks: [String: CAShapeLayer] = [:]
    private var style = Style(palette: .light, selected: nil, light: nil, brightness: 100, profile: nil, held: [])
    private var styled = false
    private var shown: Outline.Drawing

    private(set) var face = AppModel.Face.front
    private var pose = Outline.Pose.front
    /// How far the controller is off the ground during the welcome, and how flat it is pressed.
    private var hop: (height: CGFloat, squash: CGFloat) = (0, 0)
    private var turnID = 0
    private var motion: ((TimeInterval) -> Void)?
    private var motionStart = 0.0
    private var link: CADisplayLink?
    private var needsDrawing = false
    private var hovered: Int?
    private var dragStart: (x: CGFloat, turn: Double)?
    private var dragged = false

    private static let paddles = ["P1", "P2", "P3", "P4"]
    private static let parts = ["A", "B", "X", "Y", "menu", "view", "guide", "profile", "stickL", "stickR", "up", "down", "left", "right", "LB", "RB", "LT", "RT"] + paddles

    override var isFlipped: Bool { true }

    init() {
        rest = [outline.draw(.front), outline.draw(.back)]
        shown = rest[0]
        super.init(frame: .zero)
        wantsLayer = true
        setAccessibilityElement(false)
        let root = CALayer()
        layer = root
        func add(_ l: CAShapeLayer) -> CAShapeLayer {
            l.fillColor = nil; l.lineCap = .round; l.lineJoin = .round
            root.addSublayer(l)
            return l
        }
        _ = add(lines)
        for n in Self.parts { fills[n] = add(CAShapeLayer()) }
        for n in Outline.marks.keys where n != "guide" { marks[n] = add(CAShapeLayer()) }
        _ = add(glow)
        for d in dashes { _ = add(d) }
    }
    required init?(coder: NSCoder) { fatalError("not used") }

    // MARK: Drawing

    private var windowLayout: Layout { Layout(size: bounds.size) }

    override func layout() {
        super.layout()
        layer?.frame = bounds
        show(shown)
        restyle(0)
    }
    override func viewDidChangeBackingProperties() {
        super.viewDidChangeBackingProperties()
        for l in layer?.sublayers ?? [] { l.contentsScale = window?.backingScaleFactor ?? 2 }
    }

    private func place() -> CGAffineTransform {
        let f = windowLayout, k = f.pointsPerUnit
        return CGAffineTransform(translationX: f.center.x, y: f.center.y - hop.height * 48 * k)
            .scaledBy(x: k * (1 + hop.squash / 2), y: k * (1 - hop.squash)).translatedBy(x: -450, y: -450)
    }

    private func show(_ d: Outline.Drawing) {
        shown = d
        guard bounds.width > 100 else { return }
        let t = place()
        func path(_ shapes: [[SIMD2<Double>]], closed: Bool) -> CGPath {
            let p = CGMutablePath()
            for s in shapes where s.count > 1 {
                p.addLines(between: s.map { CGPoint(x: $0.x, y: $0.y) }, transform: t)
                if closed { p.closeSubpath() }
            }
            return p
        }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        lines.path = path(d.lines.map(\.points), closed: false)
        for (n, l) in fills { l.path = d.faces[n].map { path($0, closed: true) } }
        // A paddle's fill fades in as the back comes to face you, so it never shows through the body.
        let facing = Float(max(0, min(1, (-cos(d.pose.turn * .pi / 180) - 0.9) / 0.09)))
        for n in Self.paddles { fills[n]?.opacity = facing }
        for (n, l) in marks { l.path = path(d.lines.filter { Outline.marks[n]!.contains($0.part) }.map(\.points), closed: false) }
        glow.path = d.faces["light"].map { path($0, closed: true) }
        for (i, l) in dashes.enumerated() { l.path = i < d.dashes.count ? path([[d.dashes[i].0, d.dashes[i].1]], closed: false) : nil }
        CATransaction.commit()
    }

    /// Works out the view for the current angle. The two usual views are kept ready.
    private func redraw() {
        needsDrawing = false
        let l = leaning["stickL"] ?? .zero, r = leaning["stickR"] ?? .zero
        if l == .zero, r == .zero, let ready = rest.first(where: { $0.pose == pose }) { return show(ready) }
        show(outline.draw(pose, left: SIMD2(l), right: SIMD2(r)))
    }

    // MARK: Look

    func style(_ new: Style) {
        guard new != style || !styled else { return }
        // Down is quick, up is slower, so even a short tap is easy to see.
        let releasing = !style.held.isSubset(of: new.held)
        let time = !styled || reduceMotion ? 0 : releasing ? 0.22 : new.held.isEmpty ? 0.18 : 0.06
        style = new; styled = true
        restyle(time)
    }

    private func restyle(_ time: Double) {
        let p = style.palette, thin = 1.1 * max(0.9, min(1.25, windowLayout.scale))
        func color(_ c: RGB) -> CGColor { NSColor(c).cgColor }
        let pressed = Set(style.held.map { Self.part[$0]! }), pushed = Set(leaning.keys)
        CATransaction.begin()
        CATransaction.setAnimationDuration(time)
        if time == 0 { CATransaction.setDisableActions(true) }
        lines.strokeColor = color(p.text); lines.lineWidth = thin
        for (n, l) in fills {
            let down = pressed.contains(n)
            var fill: RGB?
            if let paddle = Self.paddles.firstIndex(of: n).map({ $0 + 1 }) {
                // A pressed paddle is also the selected one, so it goes gray for as long as it is held.
                fill = down ? p.muted : paddle == style.selected ? p.text : paddle == hovered ? p.tint : nil
                l.strokeColor = fill == p.tint ? color(p.text) : nil
            } else {
                // A stick that is only pushed is gray; clicked, it is solid like the other buttons.
                fill = down ? p.text : pushed.contains(n) ? p.quiet : nil
                l.strokeColor = fill == nil ? nil : color(p.text)
            }
            l.fillColor = color(fill ?? p.text).copy(alpha: fill == nil ? 0 : 1)
            l.lineWidth = thin
        }
        for (n, l) in marks { l.strokeColor = color(p.window).copy(alpha: pressed.contains(n) ? 1 : 0); l.lineWidth = thin * 1.4 }
        glow.strokeColor = color(pressed.contains("guide") ? p.window : p.text); glow.lineWidth = thin * 0.8
        glow.fillColor = pressed.contains("guide") ? color(p.window) : color(style.light ?? p.window).copy(alpha: style.light == nil ? 0 : Self.glow(style.brightness))
        lights = style.profile.map { (1...3).contains($0) ? $0 : 0 } ?? 0
        for (i, l) in dashes.enumerated() { l.strokeColor = color(i < lights ? p.text : p.hair); l.lineWidth = thin * 1.8 }
        CATransaction.commit()
        lit = pressed.union(pushed)
    }

    /// How strong the light looks. Eyes see the middle of the range as brighter than the number says. At 0% the light is off.
    static func glow(_ percent: Int) -> CGFloat { pow(CGFloat(percent) / 100, 0.67) }

    /// How many profile lights are on: one for profile 1, two for 2, three for 3.
    private(set) var lights = 0
    /// Parts shown as pressed right now.
    private(set) var lit = Set<String>()

    /// Which part fills for a control.
    private static let part: [Control: String] = [
        .a: "A", .b: "B", .x: "X", .y: "Y", .dpadUp: "up", .dpadDown: "down", .dpadLeft: "left", .dpadRight: "right",
        .lb: "LB", .rb: "RB", .lt: "LT", .rt: "RT", .leftStick: "stickL", .rightStick: "stickR",
        .menu: "menu", .view: "view", .guide: "guide", .profile: "profile", .p1: "P1", .p2: "P2", .p3: "P3", .p4: "P4",
    ]

    // MARK: Sticks

    private var sticks = Sticks.rest
    /// Sticks away from the middle right now, and how they lean.
    private(set) var leaning: [String: SIMD2<Float>] = [:]

    func tilt(_ now: Sticks) { sticks = now; lean() }

    private func lean() {
        var now: [String: SIMD2<Float>] = [:]
        if interactive {
            if sticks.left != .zero { now["stickL"] = sticks.left }
            if sticks.right != .zero { now["stickR"] = sticks.right }
        }
        guard now != leaning else { return }
        let recolor = Set(now.keys) != Set(leaning.keys)
        leaning = now
        if recolor { restyle(reduceMotion ? 0 : 0.06) }
        needsDrawing = true
        run()
    }

    // MARK: For the tour

    /// Nothing on the controller may shift when a button is pressed.
    var isStill: Bool { motion == nil && hop.height == 0 && hop.squash == 0 && pose == Self.pose(face) }
    /// How much of the window's height the controller takes.
    var shareOfWindow: CGFloat {
        let y = rest[face == .front ? 0 : 1].lines.flatMap(\.points).map(\.y)
        return (y.max()! - y.min()!) * windowLayout.pointsPerUnit / max(1, bounds.height)
    }
    #if DEBUG
    var danceStart: Date?
    var halfAfter: TimeInterval?
    /// Where a paddle is drawn, in window coordinates.
    func windowPoint(ofPaddle n: Int) -> CGPoint { convert(windowLayout.touch(n), to: nil) }
    #endif

    // MARK: Turning

    private static func pose(_ f: AppModel.Face) -> Outline.Pose { f == .front ? .front : .back }

    /// Runs a movement in step with the screen.
    private func run() {
        guard link == nil else { return }
        let l = displayLink(target: self, selector: #selector(tick))
        l.preferredFrameRateRange = CAFrameRateRange(minimum: 30, maximum: 60, preferred: 60)
        l.add(to: .main, forMode: .common)
        link = l
    }

    @objc private func tick(_ l: CADisplayLink) {
        motion?(CACurrentMediaTime() - motionStart)
        if motion != nil || needsDrawing { redraw() }
        if motion == nil { link?.invalidate(); link = nil }
    }

    /// `step` gets 0 to 1. The end always comes, even while the window is hidden and nothing is drawn.
    private func animate(_ length: Double, _ step: @escaping (Double) -> Void, done: @escaping () -> Void) {
        turnID += 1
        let id = turnID
        motionStart = CACurrentMediaTime()
        let finish = { [weak self] in
            guard let self, id == turnID, motion != nil else { return }
            motion = nil
            step(1); redraw(); done()
        }
        motion = { t in if t >= length { finish() } else { step(t / length) } }
        run()
        DispatchQueue.main.asyncAfter(deadline: .now() + length + 0.15) { finish() }
    }

    private func stop() {
        turnID += 1
        motion = nil
        hop = (0, 0)
        pose.roll = 0
        pose.turn = pose.turn.remainder(dividingBy: 360)
    }

    static let welcomeBeat = 0.25, welcomeLength = 1.5

    /// The welcome: dip, hop, one and a half turns, land on `f` with a small bounce.
    /// Runs once per connection and reports when it is half done, so the interface can join in.
    func swirl(to f: AppModel.Face) {
        guard !greeted else { return turn(to: f) }
        greeted = true
        guard !reduceMotion else { turn(to: f); return halfway() }
        stop()
        face = f
        let from = pose, end = Self.pose(f), total = Self.welcomeBeat + Self.welcomeLength
        var toldHalf = false
        animate(total) { [weak self] all in
            guard let self else { return }
            // A short beat first, so the green light is seen from the front.
            let u = max(0, (all * total - Self.welcomeBeat) / Self.welcomeLength)
            #if DEBUG
            if u > 0, danceStart == nil { danceStart = Date() }
            #endif
            let v = max(0, (u - 0.10) / 0.90), e = 1 - pow(1 - v, 3)
            pose = .init(turn: from.turn + (end.turn + 360 - from.turn) * e, tilt: from.tilt + (end.tilt - from.tilt) * e, roll: u >= 1 ? 0 : 4.6 * sin(.pi * e))
            hop = u >= 1 ? (0, 0) : Self.hop(u)
            if u >= 0.5, !toldHalf {
                toldHalf = true
                #if DEBUG
                halfAfter = danceStart.map { Date().timeIntervalSince($0) }
                #endif
                halfway()
            }
        } done: { [weak self] in self?.pose = end; self?.redraw() }
    }

    /// Height and squash along the welcome, `u` from 0 to 1: dip, hop, bounce, settle.
    private static func hop(_ u: Double) -> (height: CGFloat, squash: CGFloat) {
        func arc(_ a: Double, _ b: Double) -> CGFloat { let v = (u - a) / (b - a); return 4 * v * (1 - v) }
        switch u {
        case ..<0.16: return (-0.35 * arc(0, 0.16), 0.06 * arc(0, 0.16))
        case ..<0.62: return (0.9 * arc(0.16, 0.62), -0.02 * arc(0.16, 0.62))
        case ..<0.70: return (-0.10 * arc(0.62, 0.70), 0.04 * arc(0.62, 0.70))
        case ..<0.90: return (0.3 * arc(0.70, 0.90), 0)
        default: return (-0.04 * arc(0.90, 1), 0.012 * arc(0.90, 1))
        }
    }

    func turn(to f: AppModel.Face, force: Bool = false) {
        guard f != face || force else { return }
        stop()
        face = f
        let from = pose, end = Self.pose(f)
        // The short way round.
        let way = f == .front ? -from.turn : (180 - from.turn).remainder(dividingBy: 360)
        turning(true)
        if reduceMotion { pose = end; redraw(); turning(false); return }
        animate(0.55) { [weak self] t in
            let e = 1 - pow(1 - t, 5)
            self?.pose = .init(turn: from.turn + way * e, tilt: from.tilt + (end.tilt - from.tilt) * e)
        } done: { [weak self] in self?.pose = end; self?.redraw(); self?.turning(false) }
    }

    // MARK: Mouse

    private func paddle(at e: NSEvent) -> Int? {
        guard interactive, face == .back, motion == nil else { return nil }
        let at = convert(e.locationInWindow, from: nil)
        let shapes = Self.paddles.map { fills[$0]?.path }
        if let i = shapes.firstIndex(where: { $0?.contains(at) == true }) { return i + 1 }
        // The paddles are thin, so a near miss counts too.
        for near in [10, 22] as [CGFloat] {
            if let i = shapes.firstIndex(where: { $0?.copy(strokingWithWidth: near, lineCap: .round, lineJoin: .round, miterLimit: 1).contains(at) == true }) { return i + 1 }
        }
        return nil
    }

    private func setHovered(_ n: Int?) {
        guard n != hovered else { return }
        hovered = n
        restyle(reduceMotion ? 0 : 0.12)
        (n == nil ? NSCursor.arrow : .pointingHand).set()
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(NSTrackingArea(rect: bounds, options: [.mouseMoved, .mouseEnteredAndExited, .activeInKeyWindow], owner: self))
    }
    override func mouseMoved(with e: NSEvent) { setHovered(paddle(at: e)) }
    override func mouseExited(with e: NSEvent) { setHovered(nil) }

    override func mouseDown(with e: NSEvent) {
        dragStart = (e.locationInWindow.x, pose.turn.remainder(dividingBy: 360))
        dragged = false
    }

    override func mouseDragged(with e: NSEvent) {
        guard interactive, let s = dragStart else { return }
        let dx = e.locationInWindow.x - s.x
        if !dragged {
            guard abs(dx) > 4 else { return }
            dragged = true
            stop()
            turning(true)
        }
        pose.turn = s.turn + dx * 0.5
        needsDrawing = true
        run()
    }

    override func mouseUp(with e: NSEvent) {
        defer { dragStart = nil }
        guard dragged else { if let n = paddle(at: e) { pick(n) }; return }
        // Settle on whichever side is nearer.
        let f: AppModel.Face = Int((pose.turn / 180).rounded()) % 2 == 0 ? .front : .back
        turn(to: f, force: true)
        turnedByHand(f)
    }
}
