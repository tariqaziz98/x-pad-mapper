import XCTest
@testable import LineArt

final class OutlineTests: XCTestCase {
    /// The app must draw exactly what the approved design shows, from every side.
    func testMatchesTheDesign() throws {
        let file = try JSONSerialization.jsonObject(with: Data(contentsOf: Bundle.module.url(forResource: "expected", withExtension: "json")!)) as! [[String: Any]]
        let outline = Outline()
        for view in file {
            let pose = view["pose"] as! [Double], want = view["lines"] as! [[Any]]
            let got = outline.draw(.init(turn: pose[0], tilt: pose[1], roll: pose[2])).lines
            XCTAssertEqual(got.map(\.part), want.map { $0[0] as! Int }, "\(pose)")
            for (g, w) in zip(got, want) {
                XCTAssertEqual(g.samples, w[1] as! Int, accuracy: 2, "\(pose) \(g.part)")
                let a = w[2] as! [Double], b = w[3] as! [Double]
                for (p, q) in [(g.points.first!, a), (g.points.last!, b)] { XCTAssertLessThan(hypot(p.x - q[0], p.y - q[1]), 2, "\(pose) \(g.part)") }
            }
        }
    }

    func testFilledShapes() {
        let outline = Outline(), front = outline.draw(.front), back = outline.draw(.back)
        XCTAssertEqual(Set(front.faces.keys), ["A", "B", "X", "Y", "menu", "view", "guide", "profile", "stickL", "stickR", "light", "LB", "RB", "up", "down", "left", "right"])
        XCTAssertEqual(Set(back.faces.keys), ["P1", "P2", "P3", "P4", "LB", "RB", "LT", "RT"])
        XCTAssertEqual(front.dashes.count, 3); XCTAssertEqual(back.dashes.count, 0)
        func middle(_ d: Outline.Drawing, _ n: String) -> Double { let p = d.faces[n]![0]; return p.map(\.x).reduce(0, +) / Double(p.count) }
        // Seen from behind, the right hand is on the left.
        for n in ["P1", "P2", "RB", "RT"] { XCTAssertLessThan(middle(back, n), 450, n) }
        for n in ["P3", "P4", "LB", "LT"] { XCTAssertGreaterThan(middle(back, n), 450, n) }
        XCTAssertLessThan(middle(front, "LB"), 450); XCTAssertGreaterThan(middle(front, "RB"), 450)
    }

    /// The button sits on a slope, so its circle is stretched to look round from the front.
    func testLogoLooksRound() {
        let front = Outline().draw(.front)
        for n in ["guide", "light"] {
            let p = front.faces[n]!.joined(), x = p.map(\.x), y = p.map(\.y)
            XCTAssertEqual(x.max()! - x.min()!, y.max()! - y.min()!, accuracy: 0.6, n)
        }
    }

    func testLeaningAStickMovesOnlyThatStick() {
        let outline = Outline(), rest = outline.draw(.front), pushed = outline.draw(.front, left: [1, 0])
        XCTAssertGreaterThan(pushed.faces["stickL"]![0][0].x, rest.faces["stickL"]![0][0].x + 10)
        for n in ["stickR", "A", "guide"] { XCTAssertEqual(pushed.faces[n], rest.faces[n]) }
        let up = outline.draw(.front, right: [0, 1])
        XCTAssertLessThan(up.faces["stickR"]![0][0].y, rest.faces["stickR"]![0][0].y - 5)
    }

    func testIsFastEnoughToTurnSmoothly() {
        let outline = Outline(), start = Date()
        for i in 0..<30 { _ = outline.draw(.init(turn: Double(i) * 12, tilt: 12, roll: 3)) }
        let each = Date().timeIntervalSince(start) / 30 * 1000
        print("one view takes \(String(format: "%.1f", each)) ms")
        XCTAssertLessThan(each, 40)
    }
}
