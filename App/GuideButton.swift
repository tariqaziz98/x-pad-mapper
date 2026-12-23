import PaddleCore
import SceneKit

/// The round button in the middle. The X-Pad mark lights up on a disc in the color of the body.
/// A faint halo on the body shows that it is a light.
/// The mark is our own, added on top of Rusfort's model. Don't put Microsoft's logo here.
@MainActor
final class GuideButton {
    private let disc = SCNMaterial(), logo = SCNMaterial()
    private weak var shell: SCNMaterial?

    // Where the button sits, in model units: center, radius and how far the panel leans back.
    private static let center = SCNVector3(0, -1.005, 4.13), radius: CGFloat = 0.56, lean: CGFloat = 0.9034

    /// `pitch` is the model's tilt in the front view. The disc is stretched just enough to look truly round from there.
    init(on parent: SCNNode, shell: SCNMaterial, pitch: CGFloat) {
        self.shell = shell
        let stretch = 1 / (cos(Self.lean) * sin(pitch) + sin(Self.lean) * cos(pitch))
        let node = SCNNode()
        node.position = Self.center
        node.eulerAngles.x = Self.lean
        node.scale = SCNVector3(Self.radius, Self.radius * stretch, Self.radius)

        let round = NSBezierPath(ovalIn: NSRect(x: -1, y: -1, width: 2, height: 2))
        round.flatness = 0.002
        let body = SCNShape(path: round, extrusionDepth: 0.12)
        body.chamferRadius = 0.03
        disc.lightingModel = .physicallyBased
        disc.roughness.contents = 0.6
        body.materials = [disc]
        node.addChildNode(SCNNode(geometry: body))

        let mark = SCNShape(path: Self.mark(), extrusionDepth: 0.004)
        // The light shows its exact color, unaffected by the scene.
        logo.lightingModel = .constant
        logo.isDoubleSided = true
        mark.materials = [logo]
        let markNode = SCNNode(geometry: mark)
        markNode.position.z = 0.064
        markNode.scale = SCNVector3(0.96, 0.96, 1)
        node.addChildNode(markNode)
        parent.addChildNode(node)

        // The halo is painted on the body itself, measured from the button's rim, so it can't come from anywhere else.
        shell.shaderModifiers = (shell.shaderModifiers ?? [:]).merging([.fragment: """
        #pragma arguments
        float3 haloColor;
        float3 haloCenter;
        float4 haloShape;
        #pragma body
        float3 hp = (scn_node.inverseModelViewTransform * float4(_surface.position, 1.0)).xyz - haloCenter;
        float hc = cos(haloShape.z), hs = sin(haloShape.z);
        float rim = length(float2(hp.x / haloShape.x, (hp.y * hc + hp.z * hs) / haloShape.y));
        float off = abs(-hp.y * hs + hp.z * hc);
        float fade = exp(-4.0 * max(rim - 1.0, 0.0)) * (1.0 - smoothstep(1.0, 1.9, rim)) * (1.0 - smoothstep(0.25, 0.6, off));
        _output.color.rgb += haloColor * fade * _output.color.a;
        """]) { $1 }
        shell.setValue(NSValue(scnVector3: Self.center), forKey: "haloCenter")
        shell.setValue(NSValue(scnVector4: SCNVector4(Self.radius, Self.radius * stretch, Self.lean, 0)), forKey: "haloShape")
        shell.setValue(NSValue(scnVector3: SCNVector3Zero), forKey: "haloColor")
    }

    /// Call inside the caller's transaction, so it fades along with everything else.
    func style(palette p: Palette, body: RGB, light: RGB?, down: Bool) {
        disc.diffuse.contents = NSColor(down ? p.highlight : body)
        disc.emission.contents = down ? NSColor(p.highlight).blended(withFraction: 0.7, of: .black) ?? .black : NSColor.black
        logo.diffuse.contents = NSColor(down ? p.onFill : light.map(Self.visible) ?? p.paddle)
        func linear(_ v: UInt8) -> CGFloat { 0.13 * pow(CGFloat(v) / 255, 2.2) }
        let halo = light.map { SCNVector3(linear($0.r), linear($0.g), linear($0.b)) } ?? SCNVector3Zero
        shell?.setValue(NSValue(scnVector3: halo), forKey: "haloColor")
    }

    /// With the light almost off, the logo is still there in dark gray.
    private static func visible(_ c: RGB) -> RGB {
        let lift = 72 - Int(max(c.r, c.g, c.b))
        guard lift > 0 else { return c }
        return RGB(UInt8(Int(c.r) + lift), UInt8(Int(c.g) + lift), UInt8(Int(c.b) + lift))
    }

    /// The X-Pad mark in a circle of radius 1: four paddles that form an X. Same shape as Model/xpad_mark.py.
    private static func mark() -> NSBezierPath {
        let path = NSBezierPath(), n = 48
        let r0: CGFloat = 84, r1: CGFloat = 366, bow: CGFloat = 30, scale: CGFloat = 0.9 / 446
        for (sx, sy) in [(1, 1), (-1, 1), (-1, -1), (1, -1)] as [(CGFloat, CGFloat)] {
            // The upper right paddle, mirrored into each corner. A circle grows while it moves along the bow.
            let u = CGFloat(0.5).squareRoot()
            func middle(_ t: CGFloat) -> CGPoint {
                let r = r0 + (r1 - r0) * t, b = bow * 4 * t * (1 - t)
                return CGPoint(x: u * (r + b), y: u * (r - b))
            }
            func size(_ t: CGFloat) -> CGFloat { 38 + 42 * t }
            func edge(_ t: CGFloat, _ side: CGFloat) -> CGFloat {
                let e: CGFloat = 1e-4, p = middle(t - e), q = middle(t + e)
                let grow = (size(t + e) - size(t - e)) / hypot(q.x - p.x, q.y - p.y)
                return atan2(q.y - p.y, q.x - p.x) + side * acos(-grow)
            }
            var points: [CGPoint] = []
            func add(_ t: CGFloat, _ angle: CGFloat) {
                let m = middle(t)
                points.append(CGPoint(x: sx * scale * (m.x + size(t) * cos(angle)), y: sy * scale * (m.y + size(t) * sin(angle))))
            }
            func cap(_ t: CGFloat, _ start: CGFloat, _ end: CGFloat) {
                var end = end
                while end > start { end -= 2 * .pi }
                for i in 1..<n { add(t, start + (end - start) * CGFloat(i) / CGFloat(n)) }
            }
            for i in 0...n { add(CGFloat(i) / CGFloat(n), edge(CGFloat(i) / CGFloat(n), 1)) }
            cap(1, edge(1, 1), edge(1, -1))
            for i in (0...n).reversed() { add(CGFloat(i) / CGFloat(n), edge(CGFloat(i) / CGFloat(n), -1)) }
            cap(0, edge(0, -1), edge(0, 1))
            path.move(to: points[0])
            for p in points.dropFirst() { path.line(to: p) }
            path.close()
        }
        path.flatness = 0.002
        return path
    }
}
