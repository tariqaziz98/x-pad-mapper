import PaddleCore
import SceneKit
import SwiftUI

/// The 3D controller. Turns to the requested side, highlights the selected paddle and lights the middle button.
struct ControllerStage: NSViewRepresentable {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Binding var face: AppModel.Face
    let selectedPaddle: Int?
    let light: RGB?
    /// The profile whose lights are on, nil for none.
    let profile: Int?
    let held: Set<Control>
    let interactive: Bool
    let greeting: Bool
    let pick: (Int) -> Void
    /// Hands over the view so stick movement can reach it directly.
    let follow: (StageView) -> Void
    /// Where parts end up in the view once the model has finished turning.
    let anchors: ([String: CGPoint]) -> Void
    let turning: (Bool) -> Void
    /// The welcome animation is half done.
    let halfway: () -> Void

    func makeNSView(context: Context) -> StageView { let v = StageView(); follow(v); return v }

    func updateNSView(_ v: StageView, context: Context) {
        v.pick = pick
        v.anchors = anchors
        v.turning = turning
        v.halfway = halfway
        v.turnedByHand = { face = $0 }
        v.interactive = interactive
        v.reduceMotion = reduceMotion
        v.style(palette: scheme.palette, selected: selectedPaddle, light: light, profile: profile, held: held)
        if greeting { v.swirl(to: face) } else { v.greeted = false; v.turn(to: face) }
    }
}

/// Keeps the shadow under the controller: narrower while it is seen from the side, smaller and fainter while it hops.
private final class ShadowFollower: NSObject, SCNSceneRendererDelegate, @unchecked Sendable {
    private let pivot, shadow: SCNNode
    var strength: CGFloat = 0
    private var shown: (CGFloat, CGFloat) = (-1, -1)
    init(pivot: SCNNode, shadow: SCNNode) { self.pivot = pivot; self.shadow = shadow }

    func renderer(_ renderer: SCNSceneRenderer, updateAtTime time: TimeInterval) {
        let now = pivot.presentation, up = max(0, now.position.y)
        let turned = abs(cos(now.eulerAngles.y))
        let width = (0.42 + 0.58 * turned) * (1 - 0.16 * min(1, up)), opacity = strength * now.opacity * (1 - 0.45 * min(1, up))
        // Only touch it when something changed, so a still scene stays still.
        guard abs(width - shown.0) > 0.001 || abs(opacity - shown.1) > 0.001 else { return }
        shown = (width, opacity)
        SCNTransaction.begin()
        SCNTransaction.animationDuration = 0
        shadow.scale = SCNVector3(width, 1, 1)
        shadow.opacity = opacity
        SCNTransaction.commit()
    }
}

final class StageView: SCNView {
    var pick: (Int) -> Void = { _ in }
    var anchors: ([String: CGPoint]) -> Void = { _ in }
    var turning: (Bool) -> Void = { _ in }
    var halfway: () -> Void = {}
    var turnedByHand: (AppModel.Face) -> Void = { _ in }
    var interactive = false { didSet { if interactive != oldValue { lean() } } }
    var greeted = false
    var reduceMotion = false

    private let pivot = SCNNode()
    private var guide: GuideButton?
    private let camera = SCNNode()
    private let ground = SCNNode()
    private var follower: ShadowFollower?
    private var parts: [String: SCNNode] = [:]
    private var materials: [String: SCNMaterial] = [:]
    private var face = AppModel.Face.front
    private var turnID = 0
    private var styled: (palette: Palette, selected: Int?, light: RGB?, profile: Int?, held: Set<Control>)?
    private var hovered: Int?
    private var dragStart: (x: CGFloat, yaw: CGFloat)?
    private var dragged = false
    private var reported: [String: CGPoint] = [:]

    private static let paddles = ["P1", "P2", "P3", "P4"]
    /// The outer blade of each paddle, where a finger rests. Same units as the model.
    private static let touchPoints = [
        "P1": SCNVector3(2.34, -0.42, 0.6), "P2": SCNVector3(2.6, -1.62, 1.1),
        "P3": SCNVector3(-2.34, -0.42, 0.6), "P4": SCNVector3(-2.6, -1.62, 1.1),
    ]

    init() {
        super.init(frame: .zero, options: nil)
        let scene = SCNScene()
        self.scene = scene
        backgroundColor = .clear
        antialiasingMode = .multisampling4X
        setAccessibilityElement(false)

        camera.camera = SCNCamera()
        camera.camera!.fieldOfView = 18
        camera.position = SCNVector3(0, 0.2, 38)
        scene.rootNode.addChildNode(camera)
        pointOfView = camera

        scene.lightingEnvironment.contents = Self.studio()
        scene.lightingEnvironment.intensity = 1.5
        let key = SCNNode()
        key.light = SCNLight()
        key.light!.type = .directional
        key.light!.intensity = 500
        key.eulerAngles = SCNVector3(-0.9, -0.4, 0)
        scene.rootNode.addChildNode(key)

        pivot.eulerAngles = Self.pose(.front)
        pivot.opacity = 0
        scene.rootNode.addChildNode(pivot)
        ground.geometry = {
            let plane = SCNPlane(width: 12.6, height: 1.0), m = plane.firstMaterial!
            m.lightingModel = .constant
            m.diffuse.contents = Self.softEllipse()
            m.writesToDepthBuffer = false
            return plane
        }()
        ground.position = SCNVector3(0, -5.42, 0)
        ground.opacity = 0
        ground.renderingOrder = -1
        scene.rootNode.addChildNode(ground)
        follower = ShadowFollower(pivot: pivot, shadow: ground)
        delegate = follower
        Task { await load() }
    }

    required init?(coder: NSCoder) { fatalError("not used") }

    private func load() async {
        guard let url = Bundle.main.url(forResource: "controller", withExtension: "usdc") else { return }
        nonisolated(unsafe) let model = await Task.detached { try? SCNScene(url: url) }.value
        let maps = await Task.detached { Finish.loadMaps() }.value
        guard let model, let maps else { return }
        for child in model.rootNode.childNodes { pivot.addChildNode(child) }
        for name in Self.partNames {
            guard let node = pivot.childNode(withName: name, recursively: true) else { continue }
            let m: SCNMaterial
            if name.hasPrefix("letter") {
                m = SCNMaterial()
                m.lightingModel = .physicallyBased
                m.metalness.contents = 0.0
                m.roughness.contents = 0.45
            } else { m = Finish.material(maps, dashes: name == "shell", stick: Finish.Stick.all[name]) }
            (node.geometry.map { [$0] } ?? node.childNodes.compactMap(\.geometry)).forEach { $0.materials = [m] }
            parts[name] = node
            materials[name] = m
        }
        if let parent = parts["guide"]?.parent, let shell = materials["shell"] {
            parts["guide"]?.isHidden = true       // replaced by one that carries the logo
            guide = GuideButton(on: parent, shell: shell, pitch: Self.pose(.front).x)
        }
        addArrows()
        restyle()
        SCNTransaction.begin()
        SCNTransaction.animationDuration = reduceMotion ? 0 : 0.25
        pivot.opacity = 1
        SCNTransaction.commit()
        reportAnchors()
    }

    private static func softEllipse() -> NSImage {
        NSImage(size: NSSize(width: 512, height: 512), flipped: false) { r in
            let stops = (0...12).map { NSColor(white: 0, alpha: pow(0.5 + 0.5 * cos(.pi * Double($0) / 12), 1.4)) }
            NSGradient(colors: stops)!.draw(in: NSBezierPath(ovalIn: r), relativeCenterPosition: .zero)
            return true
        }
    }

    /// A soft studio: bright overhead, dim floor, two tall side lights for edges.
    private static func studio() -> NSImage {
        NSImage(size: NSSize(width: 512, height: 256), flipped: false) { r in
            NSGradient(colors: [NSColor(white: 0.34, alpha: 1), NSColor(white: 0.46, alpha: 1), NSColor(white: 0.85, alpha: 1)])!.draw(in: r, angle: 90)
            NSColor(white: 1, alpha: 0.75).setFill()
            for x in [60, 190, 316, 446] as [CGFloat] { NSBezierPath(roundedRect: NSRect(x: x - 16, y: 96, width: 32, height: 110), xRadius: 16, yRadius: 16).fill() }
            return true
        }
    }

    // MARK: Look

    func style(palette p: Palette, selected: Int?, light: RGB?, profile: Int?, held: Set<Control>) {
        if let s = styled, s.palette.window == p.window, s.selected == selected, s.light == light, s.profile == profile, s.held == held { return }
        // Down is quick, up is slower, so even a short tap is easy to see.
        let releasing = !(styled?.held ?? []).isSubset(of: held)
        styled = (p, selected, light, profile, held)
        let pressed = Set(held.flatMap { Self.partsOf[$0] ?? [] }), pushed = Set(leaning.keys)
        SCNTransaction.begin()
        SCNTransaction.animationDuration = reduceMotion ? 0 : releasing ? 0.22 : held.isEmpty ? 0.18 : 0.06
        for (name, m) in materials {
            let paddle = Self.paddles.firstIndex(of: name).map { $0 + 1 }
            let down = pressed.contains(name)
            if name.hasPrefix("letter") { m.diffuse.contents = NSColor(down ? p.onFill : p.paddle); continue }
            var tint: RGB?, shine = p.paddle, amount = 0.0
            if let paddle {
                if paddle == selected { tint = p.highlight; shine = p.highlight; amount = 0.45 }
                else { amount = paddle == hovered ? 0.4 : 0.16 }   // dark metal on a dark body is hard to see
            }
            if down {
                // A pressed paddle is also the selected one, so it goes a clear step lighter than that.
                let c = paddle == nil ? p.highlight : p.pressed
                tint = c; shine = c; amount = paddle == nil ? 0.3 : 0.6
            }
            if pushed.contains(name) {
                // Pushed or clicked: the same blue. Both at once: a darker shade of it.
                let c = down ? p.highlight.shaded(0.72) : p.highlight
                tint = c; shine = c; amount = 0.3
            }
            Finish.set(m, tint: tint, shine: shine, amount: amount, lift: Self.lift(p))
        }
        lights = profile.map { (1...3).contains($0) ? $0 : 0 } ?? 0
        materials["shell"]?.setValue(NSValue(scnVector3: SCNVector3(lights > 0 ? 1 : 0, lights > 1 ? 1 : 0, lights > 2 ? 1 : 0)), forKey: "dashes")
        for (control, arrow) in arrows { arrow.opacity = held.contains(control) ? 1 : 0 }
        lit = pressed.union(pushed)
        follower?.strength = p.window.luminance < 0.1 ? 0.34 : 0.10
        guide?.style(palette: p, body: Finish.body(lift: Self.lift(p)), light: light, down: pressed.contains("guide"))
        SCNTransaction.commit()
    }

    /// How many profile lights are on: one for profile 1, two for 2, three for 3.
    private(set) var lights = 0

    /// The real controller is nearly black, so it needs lifting off a dark window.
    private static func lift(_ p: Palette) -> Float { p.window.luminance < 0.1 ? 0.045 : 0.008 }

    private func restyle() {
        guard let s = styled else { return }
        styled = nil
        style(palette: s.palette, selected: s.selected, light: s.light, profile: s.profile, held: s.held)
    }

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
        let recolor = Set(now.keys) != Set(leaning.keys)
        leaning = now
        SCNTransaction.begin()
        // Just long enough to join the steps into one movement.
        SCNTransaction.animationDuration = reduceMotion ? 0 : 0.05
        SCNTransaction.animationTimingFunction = CAMediaTimingFunction(name: .linear)
        for (name, stick) in Finish.Stick.all { materials[name]?.setValue(NSValue(scnVector3: stick.bend(now[name] ?? .zero)), forKey: "bend") }
        SCNTransaction.commit()
        if recolor { restyle() }
    }

    // MARK: Pressing

    /// Which parts light up for a control.
    private static let partsOf: [Control: [String]] = [
        .a: ["faceA", "letterA"], .b: ["faceB", "letterB"], .x: ["faceX", "letterX"], .y: ["faceY", "letterY"],
        .dpadUp: ["dpad"], .dpadDown: ["dpad"], .dpadLeft: ["dpad"], .dpadRight: ["dpad"],
        .lb: ["LB"], .rb: ["RB"], .lt: ["LT"], .rt: ["RT"], .leftStick: ["stickL"], .rightStick: ["stickR"],
        .menu: ["menuButton"], .view: ["viewButton"], .guide: ["guide"], .profile: ["profileButton"],
        .p1: ["P1"], .p2: ["P2"], .p3: ["P3"], .p4: ["P4"],
    ]
    private static let partNames = ["shell", "rings", "top", "locks", "ports"] + Set(partsOf.values.joined()).sorted()
    /// Parts shown as pressed right now.
    private(set) var lit = Set<String>()

    private var arrows: [Control: SCNNode] = [:]

    /// One small arrow per D-pad direction, shown only while pressed.
    private func addArrows() {
        guard let pad = parts["dpad"] else { return }
        let box = pad.boundingBox, x = (box.min.x + box.max.x) / 2, z = (box.min.z + box.max.z) / 2
        let front = CGFloat(box.min.y) - 0.06
        for (control, dx, dz, turn) in [(Control.dpadUp, 0.0, 1.0, 0.0), (.dpadDown, 0, -1, .pi), (.dpadLeft, -1, 0, .pi / 2), (.dpadRight, 1, 0, -.pi / 2)] {
            let path = NSBezierPath()
            path.move(to: NSPoint(x: 0, y: 0.2)); path.line(to: NSPoint(x: 0.24, y: -0.16)); path.line(to: NSPoint(x: -0.24, y: -0.16)); path.close()
            let shape = SCNShape(path: path, extrusionDepth: 0.01)
            shape.firstMaterial!.lightingModel = .constant
            shape.firstMaterial!.diffuse.contents = NSColor.white
            shape.firstMaterial!.isDoubleSided = true
            let flat = SCNNode(geometry: shape)
            flat.eulerAngles.z = CGFloat(turn)
            let node = SCNNode()
            node.addChildNode(flat)
            node.eulerAngles.x = .pi / 2          // stand up, facing the player
            node.position = SCNVector3(x + dx * 0.72, front, z + dz * 0.72)
            node.opacity = 0
            node.categoryBitMask = pad.categoryBitMask
            pad.parent?.addChildNode(node)
            arrows[control] = node
        }
    }

    /// For the tour: how much of the window's height the controller takes, measured on screen.
    var shareOfWindow: CGFloat {
        let pose = SCNNode(); pose.eulerAngles = Self.pose(face)
        guard let shell = parts["shell"] else { return 0 }
        let b = shell.boundingBox
        let ys = [b.min.x, b.max.x].flatMap { x in [b.min.z, b.max.z].map { projectPoint(pose.convertPosition(SCNVector3(x * 0.7, $0, 0), to: nil)).y } }
        return (ys.max()! - ys.min()!) / (window?.frame.height ?? 1)
    }

    /// For the tour: nothing on the model may shift when a button is pressed.
    var isStill: Bool {
        parts.values.allSatisfy { let p = $0.position, e = $0.eulerAngles; return abs(p.x) + abs(p.y) + abs(p.z) + abs(e.x) + abs(e.y) + abs(e.z) < 0.0001 }
    }

    #if DEBUG
    nonisolated(unsafe) var danceStart: Date?
    var halfAfter: TimeInterval?
    /// Where a paddle is drawn, in window coordinates, for the debug tour.
    func windowPoint(of name: String) -> CGPoint? {
        reported[name].map { convert(CGPoint(x: $0.x, y: bounds.height - $0.y), to: nil) }
    }
    #endif

    private func setHovered(_ n: Int?) {
        guard n != hovered else { return }
        hovered = n
        restyle()
        (n == nil ? NSCursor.arrow : .pointingHand).set()
    }

    // MARK: Turning

    private static func pose(_ f: AppModel.Face) -> SCNVector3 {
        f == .front ? SCNVector3(0.10, 0, 0) : SCNVector3(-0.06, CGFloat.pi, 0)
    }

    /// The welcome: dip, hop, one and a half turns, land on `f` with a small bounce.
    /// Runs once per connection and reports when it is half done, so the interface can join in.
    func swirl(to f: AppModel.Face) {
        guard !greeted else { return turn(to: f) }
        greeted = true
        guard !reduceMotion, !parts.isEmpty else { turn(to: f); return halfway() }
        let from = pivot.eulerAngles, end = Self.pose(f), length = Self.welcomeLength
        face = f
        turnID += 1
        let id = turnID
        reportAnchors()
        var toldHalf = false
        let dance = SCNAction.customAction(duration: length) { node, t in
            let u = min(t / length, 1)
            let v = max(0, (u - 0.10) / 0.90), e = 1 - pow(1 - v, 3)
            node.eulerAngles = SCNVector3(from.x + (end.x - from.x) * e, from.y + (end.y + 2 * .pi - from.y) * e, 0.08 * sin(.pi * e))
            let hop = Self.hop(u)
            node.position.y = hop.height
            node.scale = SCNVector3(1 + hop.squash * 0.5, 1 - hop.squash, 1 + hop.squash * 0.5)
            #if DEBUG
            if self.danceStart == nil { self.danceStart = Date() }
            #endif
            if u >= 0.5, !toldHalf {
                toldHalf = true
                DispatchQueue.main.async {
                    guard id == self.turnID else { return }
                    #if DEBUG
                    self.halfAfter = self.danceStart.map { Date().timeIntervalSince($0) }
                    #endif
                    self.halfway()
                }
            }
        }
        // A short beat first, so the green light is seen from the front.
        pivot.runAction(.sequence([.wait(duration: Self.welcomeBeat), dance]), forKey: "swirl") {
            DispatchQueue.main.async { if id == self.turnID { self.stopSwirl(); self.pivot.eulerAngles = end } }
        }
    }

    static let welcomeBeat = 0.25, welcomeLength = 1.5

    /// Height and squash along the welcome, `u` from 0 to 1: dip, hop, bounce, settle.
    private static func hop(_ u: CGFloat) -> (height: CGFloat, squash: CGFloat) {
        func arc(_ a: CGFloat, _ b: CGFloat) -> CGFloat { let v = (u - a) / (b - a); return 4 * v * (1 - v) }
        switch u {
        case ..<0.16: return (-0.35 * arc(0, 0.16), 0.06 * arc(0, 0.16))
        case ..<0.62: return (1.35 * arc(0.16, 0.62), -0.02 * arc(0.16, 0.62))
        case ..<0.70: return (-0.10 * arc(0.62, 0.70), 0.04 * arc(0.62, 0.70))
        case ..<0.90: return (0.36 * arc(0.70, 0.90), 0)
        default: return (-0.04 * arc(0.90, 1), 0.012 * arc(0.90, 1))
        }
    }

    /// Any other movement takes over from the swirl at the angle it has reached.
    private func stopSwirl() {
        SCNTransaction.begin()
        SCNTransaction.animationDuration = 0
        pivot.removeAction(forKey: "swirl")
        pivot.scale = SCNVector3(1, 1, 1)
        pivot.position.y = 0
        pivot.eulerAngles.y = pivot.eulerAngles.y.truncatingRemainder(dividingBy: 2 * .pi)
        pivot.eulerAngles.z = 0
        SCNTransaction.commit()
    }

    func turn(to f: AppModel.Face, force: Bool = false) {
        guard f != face || force else { return }
        stopSwirl()
        face = f
        turnID += 1
        let id = turnID
        turning(true)
        reportAnchors()
        let move = {
            SCNTransaction.begin()
            SCNTransaction.animationDuration = self.reduceMotion ? 0 : 0.55
            SCNTransaction.animationTimingFunction = CAMediaTimingFunction(controlPoints: 0.22, 1, 0.36, 1)
            SCNTransaction.completionBlock = { DispatchQueue.main.async { if id == self.turnID { self.turning(false) } } }
            self.pivot.eulerAngles = Self.pose(f)
            SCNTransaction.commit()
        }
        // Called while SwiftUI is updating, so let that finish first.
        DispatchQueue.main.async(execute: move)
    }

    private func reportAnchors() {
        guard bounds.width > 10, !parts.isEmpty else { return }
        var out: [String: CGPoint] = [:]
        let pose = SCNNode()
        pose.eulerAngles = Self.pose(face)
        func place(_ v: SCNVector3) -> CGPoint {
            let q = projectPoint(pose.convertPosition(v, to: nil))
            return CGPoint(x: q.x, y: bounds.height - q.y)
        }
        for (name, v) in Self.touchPoints { out[name] = place(v) }
        let a = place(SCNVector3(-7.44, 0, 0)), b = place(SCNVector3(7.44, 0, 0))
        out["left"] = a.x < b.x ? a : b
        out["right"] = a.x < b.x ? b : a
        guard out != reported else { return }
        reported = out
        DispatchQueue.main.async { self.anchors(out) }
    }

    /// The controller never takes more of the window's height than this, however large the window.
    static let largestShare = 0.55
    /// Height of the controller in model units, as seen from the front or back.
    static let modelHeight = 10.0

    static func pointsPerUnit(in size: CGSize, window: CGFloat) -> CGFloat {
        min((size.width - 300) / 15.4, (size.height - 84) / 11.2, window * largestShare / modelHeight)
    }

    /// Keeps room for the labels at the sides and the switch on top at any window size.
    private func fit() {
        guard bounds.width > 340, bounds.height > 120 else { return }
        let pointsPerUnit = Self.pointsPerUnit(in: bounds.size, window: window?.frame.height ?? bounds.height)
        let visible = bounds.height / pointsPerUnit
        camera.position = SCNVector3(0, 0.2 + 18 / pointsPerUnit, visible / 2 / tan(9 * .pi / 180))
    }

    override func layout() { super.layout(); fit(); reportAnchors() }

    // MARK: Mouse

    private func paddle(at e: NSEvent) -> Int? {
        guard interactive, face == .back else { return nil }
        let at = convert(e.locationInWindow, from: nil)
        if let n = paddle(under: at) { return n }
        // The blades are thin, so a near miss counts too: look around in widening rings.
        for r in [5, 10] as [CGFloat] {
            for step in 0..<8 {
                let a = CGFloat(step) * .pi / 4
                if let n = paddle(under: CGPoint(x: at.x + r * cos(a), y: at.y + r * sin(a))) { return n }
            }
        }
        return nil
    }

    private func paddle(under p: CGPoint) -> Int? {
        var n = hitTest(p, options: [.searchMode: SCNHitTestSearchMode.closest.rawValue]).first?.node
        while let node = n { if let i = Self.paddles.firstIndex(of: node.name ?? "") { return i + 1 }; n = node.parent }
        return nil
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(NSTrackingArea(rect: bounds, options: [.mouseMoved, .mouseEnteredAndExited, .activeInKeyWindow], owner: self))
    }
    override func mouseMoved(with e: NSEvent) { setHovered(paddle(at: e)) }
    override func mouseExited(with e: NSEvent) { setHovered(nil) }

    override func mouseDown(with e: NSEvent) {
        stopSwirl()
        dragStart = (e.locationInWindow.x, pivot.eulerAngles.y)
        dragged = false
    }

    override func mouseDragged(with e: NSEvent) {
        guard interactive, let s = dragStart else { return }
        let dx = e.locationInWindow.x - s.x
        if !dragged {
            guard abs(dx) > 4 else { return }
            dragged = true
            turnID += 1
            turning(true)
        }
        SCNTransaction.begin()
        SCNTransaction.animationDuration = 0
        pivot.eulerAngles.y = s.yaw + dx * 0.009
        SCNTransaction.commit()
    }

    override func mouseUp(with e: NSEvent) {
        defer { dragStart = nil }
        guard dragged else { if let n = paddle(at: e) { pick(n) }; return }
        // Settle on whichever side is nearer, going the short way round.
        let turns = (pivot.eulerAngles.y / .pi).rounded()
        let f: AppModel.Face = Int(turns) % 2 == 0 ? .front : .back
        SCNTransaction.begin()
        SCNTransaction.animationDuration = 0
        pivot.eulerAngles.y -= turns * .pi - Self.pose(f).y
        SCNTransaction.commit()
        turn(to: f, force: true)
        turnedByHand(f)
    }
}
