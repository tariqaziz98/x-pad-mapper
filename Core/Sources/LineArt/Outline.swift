import Foundation

/// A line drawing of the controller that can be seen from any side.
/// It fills a depth map with simple surfaces, then keeps the parts of each line that nothing covers.
/// Coordinates are in a square of 900 by 900 with the controller in the middle.
public final class Outline {
    public struct Pose: Equatable, Sendable {
        /// Degrees. `turn` 0 is the front and 180 the back; `tilt` tips the top edge towards you; `roll` leans sideways.
        public var turn, tilt, roll: Double
        public init(turn: Double, tilt: Double, roll: Double = 0) { self.turn = turn; self.tilt = tilt; self.roll = roll }
        public static let front = Pose(turn: 0, tilt: 14), back = Pose(turn: 180, tilt: 10)
    }
    public struct Line: Sendable {
        /// Which seam, letter or symbol this is. 1000 and up are the outer edges of the surfaces.
        public let part: Int
        public let points: [SIMD2<Double>]
        /// How many points there were before the unneeded ones were left out.
        let samples: Int
    }
    public struct Drawing: Sendable {
        public let pose: Pose
        public let lines: [Line]
        /// Shapes to fill, for the flat parts that face you. Named as in `Part`.
        public let faces: [String: [[SIMD2<Double>]]]
        public let dashes: [(SIMD2<Double>, SIMD2<Double>)]
    }

    typealias V = SIMD3<Double>
    private struct Surface { let rows, columns: Int; let points: [V]; let wraps: Bool; let out: Double; var hasEdge = true; var stick = 0 }
    private struct Seam { let kind: UInt8; let points, normals: [V] }

    private static let size = 900, far = 60.0, scale = 48.0
    private let surfaces: [Surface]
    private let seams: [Seam]
    private let pads: [[V]]
    private var depthMap = [Float](repeating: 0, count: size * size)

    private static let digits: [Double] = {
        var out = [Double](repeating: 0, count: 128)
        for (i, c) in "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_".utf8.enumerated() { out[Int(c)] = Double(i) }
        return out
    }()
    private static func number(_ s: [UInt8], _ i: Int) -> Double {
        (digits[Int(s[i])] * 4096 + digits[Int(s[i + 1])] * 64 + digits[Int(s[i + 2])]) / 16383.9 - 8
    }
    private static func vector(_ s: [UInt8], _ i: Int) -> V { V(number(s, i), number(s, i + 3), number(s, i + 6)) }

    public init() {
        var all = [Self.body()]
        for (n, (text, parts)) in OutlineData.round.enumerated() {
            let s = Array(text.utf8), foot = Self.vector(s, 0), N = Self.vector(s, 9)
            let l = hypot(N.x, N.y), a = V(-N.y / l, N.x / l, 0)
            let b = V(N.y * a.z - N.z * a.y, N.z * a.x - N.x * a.z, N.x * a.y - N.y * a.x)
            for rings in parts {
                var points: [V] = []
                for ring in rings {
                    for j in 0..<64 {
                        let t = Double(j) / 32 * .pi
                        points.append(foot + N * ring[1] + a * (cos(t) * ring[0]) + b * (sin(t) * ring[0]))
                    }
                }
                all.append(Surface(rows: rings.count, columns: 64, points: points, wraps: true, out: -1, stick: n == 7 ? 1 : n == 8 ? 2 : 0))
            }
        }
        var pads: [[V]] = []
        for text in OutlineData.paddles {
            let s = Array(text.utf8), n = s.count / 18
            let points = (0..<2 * n).map { Self.vector(s, $0 * 9) }
            all.append(Surface(rows: 2, columns: n, points: points, wraps: false, out: 1, hasEdge: false))
            pads.append(Array(points[..<n]) + points[n...].reversed())
        }
        self.pads = pads
        surfaces = all
        seams = OutlineData.lines.split(separator: ".").map { text in
            let s = Array(text.utf8), plain = s[0] == UInt8(ascii: "p"), step = plain ? 9 : 11
            var points: [V] = [], normals: [V] = []
            for i in stride(from: 1, to: s.count, by: step) {
                points.append(Self.vector(s, i))
                if plain { continue }
                var a = Self.digits[Int(s[i + 9])] / 31.5 - 1, b = Self.digits[Int(s[i + 10])] / 31.5 - 1
                let z = 1 - abs(a) - abs(b), a0 = a
                if z < 0 { a = (1 - abs(b)) * (a0 < 0 ? -1 : 1); b = (1 - abs(a0)) * (b < 0 ? -1 : 1) }
                normals.append(V(a, b, z) / (a * a + b * b + z * z).squareRoot())
            }
            return Seam(kind: s[0], points: points, normals: normals)
        }
    }

    /// One smooth, mirrored surface.
    private static func body() -> Surface {
        let nu = 30, nt = 80, mu = 54, mt = 160, s = Array(OutlineData.hull.utf8)
        let c = (0..<nu * nt).map { number(s, $0 * 3) }
        func basis(_ f: Double) -> [Double] {
            [pow(1 - f, 3) / 6, (3 * f * f * f - 6 * f * f + 4) / 6, (-3 * f * f * f + 3 * f * f + 3 * f + 1) / 6, f * f * f / 6]
        }
        func curve(_ c: [Double], _ x: Double) -> Double { c.reduce(0) { $0 * x * x + $1 } }
        var half: [[V]] = []
        for i in 0...mu {
            let u = Double(i) / Double(mu), k = min(nu - 4, Int(u * Double(nu - 3))), b = basis(u * Double(nu - 3) - Double(k))
            let x = 7.445 * sin(u * .pi / 2), y0 = curve(OutlineData.middleY, x), z0 = curve(OutlineData.middleZ, x)
            half.append((0..<mt).map { j in
                let t = Double(j) / Double(mt) * Double(nt), q = Int(t), e = basis(t - Double(q))
                var r = 0.0
                for a in 0..<4 { for d in 0..<4 { r += b[a] * e[d] * c[(k + a) * nt + (q + d) % nt] } }
                let angle = Double(j) / Double(mt) * 2 * .pi
                return V(x, y0 + r * cos(angle), z0 + r * sin(angle))
            })
        }
        let rows = half.dropFirst().reversed().map { $0.map { V(-$0.x, $0.y, $0.z) } } + half
        return Surface(rows: rows.count, columns: mt, points: rows.flatMap { $0 }, wraps: true, out: -1)
    }

    // MARK: Sticks

    /// Where a stick's shaft meets its skirt, and which way it points.
    private static let foot = [V(-3.94, -1.795, 2.924), V(1.98, -2.711, 0.635)]
    private static let stem = [V(0, -0.9099, 0.4149), V(0, -0.9554, 0.2952)]
    /// The furthest a stick leans.
    private static let furthest = 20 * Double.pi / 180
    /// Seams that move with each stick.
    private static let capOf = [55: 1, 59: 2]

    /// Leans the shaft and carries the cap along. The skirt stays put.
    private static func bend(_ p: V, _ stick: Int, _ to: SIMD2<Double>) -> V {
        let length = (to * to).sum().squareRoot()
        guard length > 0.0001 else { return p }
        let axis = stem[stick - 1], from = p - foot[stick - 1]
        let h = max(0, min(1, ((from * axis).sum() - 0.015) / 0.2))
        let angle = furthest * min(1, length) * h * h * (3 - 2 * h)
        let k = V(-to.y, axis.z * to.x, -axis.y * to.x) / length
        let cross = V(k.y * from.z - k.z * from.y, k.z * from.x - k.x * from.z, k.x * from.y - k.y * from.x)
        return foot[stick - 1] + from * cos(angle) + cross * sin(angle) + k * ((k * from).sum() * (1 - cos(angle)))
    }

    // MARK: Drawing

    /// The controller from one side. `left` and `right` say where each stick is pushed, -1 to 1.
    public func draw(_ pose: Pose, left: SIMD2<Double> = .zero, right: SIMD2<Double> = .zero) -> Drawing {
        let rad = Double.pi / 180, far = Self.far, W = Self.size
        let cy = cos(pose.turn * rad), sy = sin(pose.turn * rad), cx = cos(pose.tilt * rad), sx = sin(pose.tilt * rad), cr = cos(pose.roll * rad), sr = sin(pose.roll * rad)
        // y points away from you, z up.
        func spin(_ p: V) -> V {
            let a = p.x * cy - p.y * sy, b = p.x * sy + p.y * cy, c = b * sx + p.z * cx
            return V(a * cr + c * sr, b * cx - p.z * sx, c * cr - a * sr)
        }
        func see(_ p: V) -> V { let k = Self.scale * far / (far + p.y); return V(450 + p.x * k, 450 - p.z * k, p.y) }
        let lean = [SIMD2.zero, left, right]
        func place(_ p: V, _ stick: Int) -> V { spin(stick == 0 || lean[stick] == .zero ? p : Self.bend(p, stick, lean[stick])) }

        struct Patch { let surface: Surface; let seen, normals: [V]; let toward: [Double] }
        var patches: [Patch] = []
        var lines: [Line] = []

        depthMap.withUnsafeMutableBufferPointer { buffer in
            let map = buffer
            map.update(repeating: 1e6)
            for s in surfaces {
                let m = s.rows, n = s.columns
                let R = s.points.map { place($0, s.stick) }, S = R.map(see)
                if s.hasEdge {
                    var N: [V] = [], G: [Double] = []
                    N.reserveCapacity(m * n); G.reserveCapacity(m * n)
                    for i in 0..<m {
                        let up = min(i + 1, m - 1) * n, down = max(i - 1, 0) * n
                        for j in 0..<n {
                            let u = R[up + j] - R[down + j], v = R[i * n + (j + 1) % n] - R[i * n + (j + n - 1) % n], p = R[i * n + j]
                            var q = V(u.y * v.z - u.z * v.y, u.z * v.x - u.x * v.z, u.x * v.y - u.y * v.x)
                            let l = (q * q).sum().squareRoot()
                            q = q / ((l == 0 ? 1 : l) * s.out)
                            let x = s.points[i * n + j].x
                            if abs(x) > 7.44 { q = spin(V(x < 0 ? -1 : 1, 0, 0)) }
                            N.append(q); G.append(-(q.x * p.x + q.y * (p.y + far) + q.z * p.z))
                        }
                    }
                    patches.append(Patch(surface: s, seen: S, normals: N, toward: G))
                }
                S.withUnsafeBufferPointer { S in
                    for i in 0..<m - 1 {
                        for j in 0..<(s.wraps ? n : n - 1) {
                            let k = (j + 1) % n
                            Self.fill(S[i * n + j], S[(i + 1) * n + j], S[(i + 1) * n + k], map)
                            Self.fill(S[i * n + j], S[(i + 1) * n + k], S[i * n + k], map)
                        }
                    }
                }
            }
            func depth(_ x: Double, _ y: Double) -> Double {
                let X = Int((x + 0.5).rounded(.down)), Y = Int((y + 0.5).rounded(.down))
                return X < 0 || Y < 0 || X >= W || Y >= W ? 1e6 : Double(map[Y * W + X])
            }

            // Seams, rims and symbols. A sample is x, y, depth, then how much it faces you and which way is out.
            for (number, seam) in seams.enumerated() {
                let plain = seam.kind == UInt8(ascii: "p"), body = seam.kind == UInt8(ascii: "n"), stick = Self.capOf[number] ?? 0
                var c: [Sample] = []
                for (i, w) in seam.points.enumerated() {
                    let r = place(w, stick), p = see(r)
                    if plain { c.append(Sample(p.x, p.y, p.z, 0, 0, 0, 0, 0)); continue }
                    let n = spin(seam.normals[i])
                    c.append(Sample(p.x, p.y, p.z, -(n.x * r.x + n.y * (r.y + far) + n.z * r.z) / far, n.x, n.z, 0, 0))
                }
                let p = Self.fine(c)
                let seen = p.map { q -> Bool in
                    if !plain {
                        return q[3] > 0.02 && (!body || depth(q[0] + q[4] * 4.5, q[1] - q[5] * 4.5) < 1e5)
                            && depth(q[0] + q[4] * 1.5, q[1] - q[5] * 1.5) > q[2] - 0.07 - 0.06 / max(0.15, q[3])
                    }
                    var m = -1e6
                    for a in -1...1 { for b in -1...1 { let z = depth(q[0] + Double(a), q[1] + Double(b)); if z > m, z < q[2] + 0.5 { m = z } } }
                    return m < -1e5 || m > q[2] - 0.035
                }
                Self.keep(p, seen, small: body ? 8 : 4, part: number, into: &lines)
            }

            // The outer edge of each smooth surface, where it turns away from you.
            for (number, patch) in patches.enumerated() {
                let n = patch.surface.columns, G = patch.toward
                var at: [Int: Sample] = [:], link: [Int: [Int]] = [:]
                func cut(_ a: Int, _ b: Int) -> Int {
                    let id = min(a, b) * 100_000 + max(a, b)
                    if at[id] == nil {
                        let t = G[a] / (G[a] - G[b]), s = patch.seen[a] + (patch.seen[b] - patch.seen[a]) * t, o = patch.normals[a] + (patch.normals[b] - patch.normals[a]) * t
                        let h = hypot(o.x, o.z)
                        at[id] = Sample(s.x, s.y, s.z, o.x / (h == 0 ? 1 : h), -o.z / (h == 0 ? 1 : h), 0, 0, 0)
                        link[id] = []
                    }
                    return id
                }
                for i in 0..<patch.surface.rows - 1 {
                    for j in 0..<n {
                        let k = (j + 1) % n, a = i * n + j, b = a + n, c = (i + 1) * n + k, d = i * n + k
                        let sa = G[a] > 0, sb = G[b] > 0, sc = G[c] > 0, sd = G[d] > 0
                        if sa == sb, sb == sc, sc == sd { continue }
                        var e: [Int] = []
                        if sa != sb { e.append(cut(a, b)) }
                        if sb != sc { e.append(cut(b, c)) }
                        if sc != sd { e.append(cut(c, d)) }
                        if sd != sa { e.append(cut(d, a)) }
                        for q in stride(from: 0, to: e.count - 1, by: 2) { link[e[q]]!.append(e[q + 1]); link[e[q + 1]]!.append(e[q]) }
                    }
                }
                var used = Set<Int>()
                for start in at.keys.sorted(by: { (link[$0]!.count, $0) < (link[$1]!.count, $1) }) where !used.contains(start) {
                    var chain = [start], k = start
                    used.insert(start)
                    while let x = link[k]!.first(where: { !used.contains($0) }) { used.insert(x); chain.append(x); k = x }
                    if chain.count > 2, link[k]!.contains(start) { chain.append(start) }
                    let p = Self.fine(chain.map { at[$0]! })
                    Self.keep(p, p.map { depth($0[0] + $0[3] * 1.6, $0[1] + $0[4] * 1.6) > $0[2] - 0.05 }, small: 8, part: 1000 + number, into: &lines) { r in
                        let q = r[r.startIndex + r.count / 2]
                        return n < 100 || depth(q[0] + q[3] * 3, q[1] + q[4] * 3) > 1e5
                    }
                }
            }
        }
        return Drawing(pose: pose, lines: lines, faces: faces(pose, spin: spin, see: see, place: place),
                       dashes: spin(V(0, -1, 0)).y < -0.15 ? Self.dashes.map { (Self.flat(see(spin($0.0))), Self.flat(see(spin($0.1)))) } : [])
    }

    private typealias Sample = SIMD8<Double>
    private static func flat(_ p: V) -> SIMD2<Double> { SIMD2(p.x, p.y) }

    /// The three profile lights, top to bottom.
    private static let dashes = [(V(-0.1791, -2.7341, 0.169), V(0.1791, -2.734, 0.169)), (V(-0.1791, -2.7819, -0.0036), V(0.1791, -2.7819, -0.0036)), (V(-0.1791, -2.8253, -0.1773), V(0.1791, -2.8253, -0.1773))]

    // MARK: Filled shapes

    /// The round edge of each part that can be filled, and the seams printed on it.
    static let faceSeams: [String: Int] = ["A": 19, "B": 23, "X": 28, "Y": 32, "menu": 36, "view": 40, "guide": 43, "profile": 48, "stickL": 55, "stickR": 59]
    public static let marks: [String: Set<Int>] = ["A": [21, 22], "B": [25, 26, 27], "X": [30, 31], "Y": [34, 35], "menu": [37, 38, 39], "view": [41, 42], "guide": [44, 45, 46, 47]]
    private static let shapes: [String: [SIMD2<Double>]] = OutlineData.resting.mapValues { text in
        let v = text.split(separator: ",").map { Double($0)! }
        return stride(from: 0, to: v.count, by: 2).map { SIMD2(v[$0], v[$0 + 1]) }
    }

    private func faces(_ pose: Pose, spin: (V) -> V, see: (V) -> V, place: (V, Int) -> V) -> [String: [[SIMD2<Double>]]] {
        var out: [String: [[SIMD2<Double>]]] = [:]
        // How squarely the front and the back face you.
        let front = -spin(V(0, -1, 0)).y
        if front > 0.25 {
            for (name, seam) in Self.faceSeams { out[name] = [seams[seam].points.map { Self.flat(see(place($0, Self.capOf[seam] ?? 0))) }] }
            out["light"] = (44...47).map { seams[$0].points.map { Self.flat(see(spin($0))) } }
        } else if front < -0.25 {
            for (i, name) in ["P3", "P1", "P4", "P2"].enumerated() { out[name] = [pads[i].map { Self.flat(see(spin($0))) }] }
        }
        for (rest, side) in [(Pose.front, "front"), (.back, "back")] where pose == rest {
            for (name, shape) in Self.shapes where name.hasPrefix(side) { out[String(name.dropFirst(side.count))] = [shape] }
        }
        return out
    }

    // MARK: Steps

    @inline(__always)
    private static func fill(_ a: V, _ b: V, _ c: V, _ map: UnsafeMutableBufferPointer<Float>) {
        let ux = b.x - a.x, uy = b.y - a.y, vx = c.x - a.x, vy = c.y - a.y, area = ux * vy - uy * vx
        if abs(area) < 1e-9 { return }
        let top = Double(size - 1)
        let y0 = Int(max(0, min(a.y, b.y, c.y).rounded(.up))), y1 = Int(max(-1, min(top, max(a.y, b.y, c.y).rounded(.down))))
        let x0 = Int(max(0, min(a.x, b.x, c.x).rounded(.up))), x1 = Int(max(-1, min(top, max(a.x, b.x, c.x).rounded(.down))))
        guard y0 <= y1, x0 <= x1 else { return }
        let sdx = vy / area, tdx = -uy / area, zb = b.z - a.z, zc = c.z - a.z
        for y in y0...y1 {
            let dy = Double(y) - a.y, dx0 = Double(x0) - a.x
            var s = (dx0 * vy - dy * vx) / area, t = (ux * dy - uy * dx0) / area
            for x in x0...x1 {
                if s >= -1e-6, t >= -1e-6, s + t <= 1.000001 {
                    let z = Float(a.z + s * zb + t * zc), o = y * size + x
                    if z < map[o] { map[o] = z }
                }
                s += sdx; t += tdx
            }
        }
    }

    /// Adds samples so that none are further apart than 1.5.
    private static func fine(_ c: [Sample]) -> [Sample] {
        var o = [c[0]]
        for i in 1..<max(1, c.count) {
            let a = c[i - 1], b = c[i], n = max(1, Int((hypot(b[0] - a[0], b[1] - a[1]) / 1.5).rounded(.up)))
            for j in 1...n { o.append(a + (b - a) * Double(j) / Double(n)) }
        }
        return o
    }

    /// Drops flickers and keeps the seen stretches whole.
    private static func keep(_ p: [Sample], _ seen: [Bool], small: Double, part: Int, into lines: inout [Line], isEdge: (ArraySlice<Sample>) -> Bool = { _ in true }) {
        let n = p.count
        var vis = seen, L = [0.0]
        for i in 1..<max(1, n) { L.append(L[i - 1] + hypot(p[i][0] - p[i - 1][0], p[i][1] - p[i - 1][1])) }
        for (state, length) in [(false, 9.0), (true, small)] {
            var i = 0
            while i < n {
                if vis[i] == state {
                    var e = i
                    while e + 1 < n, vis[e + 1] == state { e += 1 }
                    if L[e] - L[i] < length, !(i == 0 && e == n - 1), !(!state && (i == 0 || e == n - 1)) { for k in i...e { vis[k] = !state } }
                    i = e
                }
                i += 1
            }
        }
        var i = 0
        while i < n {
            if vis[i] {
                var e = i
                while e + 1 < n, vis[e + 1] { e += 1 }
                let r = p[i...e]
                if e > i, L[e] - L[i] > (isEdge(r) ? 1 : 130) {
                    lines.append(Line(part: part, points: thin(r.map { SIMD2($0[0], $0[1]) }), samples: r.count))
                }
                i = e
            }
            i += 1
        }
    }

    /// Leaves out points a straight line would pass through anyway.
    private static func thin(_ r: [SIMD2<Double>]) -> [SIMD2<Double>] {
        var hit = [Bool](repeating: false, count: r.count), stack = [(0, r.count - 1)]
        hit[0] = true; hit[r.count - 1] = true
        while let (i, j) = stack.popLast() {
            guard j - i > 1 else { continue }
            let a = r[i], d = r[j] - a, l = hypot(d.x, d.y)
            var m = 0.05, k = -1
            for q in i + 1..<j {
                let o = r[q] - a, off = l > 1e-3 ? abs(d.x * o.y - d.y * o.x) / l : hypot(o.x, o.y)
                if off > m { m = off; k = q }
            }
            if k > 0 { hit[k] = true; stack.append((i, k)); stack.append((k, j)) }
        }
        return zip(r, hit).filter(\.1).map(\.0)
    }
}
