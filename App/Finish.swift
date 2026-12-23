import AppKit
import PaddleCore
import SceneKit

/// The controller's own colors, metal, texture and printed markings, with room for highlights on top.
enum Finish {
    struct Maps: @unchecked Sendable { let color, metal, roughness, normal: NSImage }

    static func loadMaps() -> Maps? {
        func image(_ n: String) -> NSImage? { Bundle.main.url(forResource: "controller-\(n)", withExtension: "png").flatMap(NSImage.init(contentsOf:)) }
        guard let c = image("color"), let m = image("metal"), let r = image("roughness"), let n = image("normal") else { return nil }
        return Maps(color: c, metal: m, roughness: r, normal: n)
    }

    /// A textured material. `dashes` adds the three profile lights, which only the front shell has.
    static func material(_ maps: Maps, dashes: Bool, stick: Stick? = nil) -> SCNMaterial {
        let m = SCNMaterial()
        m.lightingModel = .physicallyBased
        for (slot, image) in [(m.diffuse, maps.color), (m.metalness, maps.metal), (m.roughness, maps.roughness), (m.normal, maps.normal)] {
            slot.contents = image
            slot.mipFilter = .linear
            slot.maxAnisotropy = 8
        }
        m.shaderModifiers = [.surface: """
        #pragma arguments
        float4 tint;
        float3 shine;
        float lift;
        \(dashes ? "float3 dashes;" : "")
        #pragma body
        _surface.diffuse.rgb = mix(_surface.diffuse.rgb + lift * (1.0 - _surface.metalness), tint.rgb, tint.a);
        _surface.metalness *= 1.0 - tint.a;
        _surface.emission.rgb += shine;
        \(dashes ? dashCode : "")
        """]
        m.setValue(NSValue(scnVector4: SCNVector4Zero), forKey: "tint")
        m.setValue(NSValue(scnVector3: SCNVector3Zero), forKey: "shine")
        m.setValue(NSNumber(value: Float(0)), forKey: "lift")
        if let stick {
            m.shaderModifiers![.geometry] = bendCode
            m.setValue(NSValue(scnVector3: stick.foot), forKey: "foot")
            m.setValue(NSValue(scnVector3: stick.axis), forKey: "stem")
            m.setValue(NSValue(scnVector3: SCNVector3Zero), forKey: "bend")
        }
        if dashes { m.setValue(NSValue(scnVector3: SCNVector3Zero), forKey: "dashes") }
        return m
    }

    /// Where a stick's shaft meets its skirt, and which way it points, in model units.
    struct Stick: Sendable {
        let foot, axis: SCNVector3
        static let all: [String: Stick] = [
            "stickL": Stick(foot: SCNVector3(-3.94, -1.795, 2.924), axis: SCNVector3(0, -0.9099, 0.4149)),
            "stickR": Stick(foot: SCNVector3(1.98, -2.711, 0.635), axis: SCNVector3(0, -0.9554, 0.2952)),
        ]
        /// The cap and shaft touch nothing up to at least 25 degrees, checked against the model in 16 directions.
        static let furthest: CGFloat = 20 * .pi / 180

        /// The turn that leans the stick towards `to`, as an axis scaled by the angle.
        func bend(_ to: SIMD2<Float>) -> SCNVector3 {
            let length = CGFloat((to * to).sum().squareRoot())
            let k = Self.furthest * min(1, length) / max(length, 0.0001)
            let x = CGFloat(to.x) * k, up = CGFloat(to.y) * k
            // axis x (right * x + away * up), where right is (1, 0, 0) and both are square to the axis
            return SCNVector3(-up, axis.z * x, -axis.y * x)
        }
    }

    /// Bends the shaft and carries the cap along. The skirt stays put, so nothing pokes through the rim and no gap opens.
    private static let bendCode = """
        #pragma arguments
        float3 foot;
        float3 stem;
        float3 bend;
        #pragma body
        float3 fromFoot = _geometry.position.xyz - foot;
        float angle = length(bend) * smoothstep(0.015, 0.215, dot(fromFoot, stem));
        if (angle > 0.0001) {
            float3 k = normalize(bend);
            float bc = cos(angle), bs = sin(angle);
            _geometry.position.xyz = foot + fromFoot * bc + cross(k, fromFoot) * bs + k * dot(k, fromFoot) * (1.0 - bc);
            _geometry.normal = _geometry.normal * bc + cross(k, _geometry.normal) * bs + k * dot(k, _geometry.normal) * (1.0 - bc);
        }
    """

    /// Where the dashes are in the 4096-pixel texture: 33 apart. Drawn as rounded
    /// rectangles, 20 x 74 pixels with a corner of 7, over the thinner slots in the texture.
    private static let dashCode = """
        float2 dp = _surface.diffuseTexcoord * 4096.0 - float2(1051.5, 2835.5);
        for (int i = 0; i < 3; i++) {
            float2 q = abs(dp - float2((float(i) - 1.0) * 33.0, 0.0)) - float2(3.0, 30.0);
            float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - 7.0;
            float on = dashes[i];
            float inside = 1.0 - smoothstep(-1.0, 1.0, d / max(fwidth(d), 0.5));
            _surface.diffuse.rgb = mix(_surface.diffuse.rgb, float3(0.0), inside);
            _surface.emission.rgb += inside * mix(0.09, 1.0, on) + (1.0 - inside) * on * 0.10 * exp(-max(d, 0.0) / 6.0);
        }
    """

    static func linear(_ c: RGB) -> SCNVector3 {
        func f(_ v: UInt8) -> CGFloat { let x = CGFloat(v) / 255; return x <= 0.04045 ? x / 12.92 : pow((x + 0.055) / 1.055, 2.4) }
        return SCNVector3(f(c.r), f(c.g), f(c.b))
    }

    /// The front shell's color in the texture, lifted the same way, for parts that should blend in with it.
    static func body(lift: Float) -> RGB {
        let v = UInt8((255 * (1.055 * pow(0.0097 + Double(lift), 1 / 2.4) - 0.055)).rounded())
        return RGB(v, v, v)
    }

    static func set(_ m: SCNMaterial, tint: RGB?, shine: RGB, amount: CGFloat, lift: Float) {
        let t = linear(tint ?? shine), s = linear(shine)
        m.setValue(NSValue(scnVector4: SCNVector4(t.x, t.y, t.z, tint == nil ? 0 : 1)), forKey: "tint")
        m.setValue(NSValue(scnVector3: SCNVector3(s.x * amount, s.y * amount, s.z * amount)), forKey: "shine")
        m.setValue(NSNumber(value: lift), forKey: "lift")
    }
}
