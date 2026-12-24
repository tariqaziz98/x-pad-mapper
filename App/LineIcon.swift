import LineArt
import PaddleCore
import SwiftUI

extension Path {
    /// Reads the few letters our own drawings use: M, L, H, V, C, Q and Z.
    init(drawing text: String) {
        self.init()
        var numbers: [CGFloat] = [], letter: Character = " ", word = ""
        func end() { if let v = Double(word) { numbers.append(v) }; word = "" }
        func add(_ p: inout Path) {
            func at(_ i: Int) -> CGPoint { CGPoint(x: numbers[i], y: numbers[i + 1]) }
            let now = p.currentPoint ?? .zero
            switch letter {
            case "M": p.move(to: at(0))
            case "L": p.addLine(to: at(0))
            case "H": p.addLine(to: CGPoint(x: numbers[0], y: now.y))
            case "V": p.addLine(to: CGPoint(x: now.x, y: numbers[0]))
            case "C": p.addCurve(to: at(4), control1: at(0), control2: at(2))
            case "Q": p.addQuadCurve(to: at(2), control: at(0))
            case "Z": p.closeSubpath()
            default: break
            }
            numbers = []
        }
        for c in text {
            if c.isLetter { end(); add(&self); letter = c } else if c == " " { end() } else { word.append(c) }
        }
        end(); add(&self)
    }
    fileprivate mutating func circle(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) { addEllipse(in: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r)) }
}

/// Small line pictures of the controller's inputs, drawn on a 34 by 34 grid.
struct LineIcon: View {
    enum Kind: Hashable { case button(ButtonCode), press, front, back }
    let kind: Kind
    var size: CGFloat = 34
    var color: Color
    var weight: CGFloat = 1.1

    private static let pad = Path(drawing: "M8.5 7.2C11 6.4 23 6.4 25.5 7.2C29 8.2 33 19 32.6 24.2C32.2 28.4 28.6 27.4 25.4 23.4C24 21.7 22.6 21.4 17 21.4C11.4 21.4 10 21.7 8.6 23.4C5.4 27.4 1.8 28.4 1.4 24.2C1 19 5 8.2 8.5 7.2Z")
    private static let bumper = Path(drawing: "M2.6 19.2C2.4 15.6 4 13.2 8 12.2C12.6 11 17 10.7 21.6 10.9L30.6 11.1C31.2 11.1 31.4 11.4 31.4 12V22.4C31.4 23 31.1 23.2 30.6 23.2C27.4 23.2 25.6 23.5 24 24.6C22.8 25.4 22.2 25.5 21 25.3C15 24.4 9.4 23.2 4.2 21.2C3 20.7 2.7 20.2 2.6 19.2Z")
    private static let paddles = Path(drawing: "M14.8 13H12.6L10.6 15.4M14.8 16.2H13L11 20.4M19.2 13H21.4L23.4 15.4M19.2 16.2H21L23 20.4")
    private static let buttons: Path = {
        var p = Path(drawing: "M13.4 15.2V18.8M11.6 17H15.2")
        p.circle(10.7, 12.2, 1.9); p.circle(20.5, 16.6, 1.9)
        for (x, y) in [(24.6, 10.6), (24.6, 14.2), (22.8, 12.4), (26.4, 12.4)] as [(CGFloat, CGFloat)] { p.move(to: CGPoint(x: x, y: y)); p.addLine(to: CGPoint(x: x + 0.01, y: y)) }
        return p
    }()
    private static let direction: Path = {
        var p = Path()
        p.move(to: CGPoint(x: 12.4, y: 12.4)); p.addLine(to: CGPoint(x: 12.4, y: 3.8))
        p.addQuadCurve(to: CGPoint(x: 21.6, y: 3.8), control: CGPoint(x: 17, y: 2.24))
        p.addLine(to: CGPoint(x: 21.6, y: 12.4)); p.closeSubpath()
        return p
    }()

    private var letter: (text: String, size: CGFloat)? {
        guard case .button(let b) = kind else { return nil }
        switch b {
        case .a, .b, .x, .y: return (b.name, 14)
        case .leftStick: return ("L", 11)
        case .rightStick: return ("R", 11)
        default: return nil
        }
    }

    var body: some View {
        Canvas { g, box in
            g.scaleBy(x: box.width / 34, y: box.height / 34)
            let pen = StrokeStyle(lineWidth: weight * 34 / box.width, lineCap: .round, lineJoin: .round)
            func line(_ p: Path) { g.stroke(p, with: .color(color), style: pen) }
            func round(_ r: CGFloat) { var p = Path(); p.circle(17, 17, r); line(p) }
            switch kind {
            case .press, .front: line(Self.pad); line(Self.buttons)
            case .back: line(Self.pad); line(Self.paddles)
            case .button(let b):
                switch b {
                case .a, .b, .x, .y: round(14)
                case .leftStick, .rightStick: round(14); round(9.4)
                case .dpadUp, .dpadDown, .dpadLeft, .dpadRight:
                    let turn: CGFloat = b == .dpadUp ? 0 : b == .dpadRight ? 90 : b == .dpadDown ? 180 : 270
                    let t = CGAffineTransform(translationX: 17, y: 17).rotated(by: turn * .pi / 180).translatedBy(x: -17, y: -17)
                    g.fill(Self.direction.applying(t), with: .color(color))
                    round(14)
                    line(Path(drawing: "M12.4 3.8V30.2M21.6 3.8V30.2M3.8 12.4H30.2M3.8 21.6H30.2"))
                case .lb: line(Self.bumper)
                case .rb: line(Self.bumper.applying(CGAffineTransform(translationX: 34, y: 0).scaledBy(x: -1, y: 1)))
                case .off: round(11); line(Path(drawing: "M9.2 9.2L24.8 24.8"))
                }
            }
        }
        .frame(width: size, height: size)
        .overlay { if let l = letter { Text(l.text).font(.system(size: l.size * size / 34, weight: .medium)).foregroundStyle(color) } }
        .accessibilityHidden(true)
    }
}

/// The light in a chosen color, in a ring. The Xbox logo is a trademark of Microsoft.
struct LightIcon: View {
    let light: Color
    let ring: Color
    var size: CGFloat = 32
    private static let mark = Path(drawing: "M21.04 83.12C28.77 89.9 38.92 94 50 94C61.1 94 71.23 89.9 78.97 83.12C85.86 76.11 63.15 51.19 50 41.26C36.87 51.19 14.14 76.11 21.04 83.12ZM61.96 30.3C71.13 41.16 89.4 68.11 84.24 77.65C90.34 70.09 94 60.49 94 50.01C94 37.77 89 26.69 80.91 18.72C80.91 18.72 80.81 18.64 80.61 18.56C80.38 18.48 80.05 18.4 79.58 18.4C77.41 18.4 72.3 19.99 61.96 30.3ZM19.4 18.56C19.19 18.64 19.1 18.71 19.08 18.72C11.01 26.69 6 37.77 6 50.01C6 60.48 9.66 70.08 15.76 77.64C10.62 68.08 28.88 41.15 38.05 30.3C27.71 19.98 22.59 18.4 20.43 18.4C19.95 18.4 19.61 18.48 19.4 18.57L19.4 18.56ZM50 19.02C50 19.02 39.2 12.7 30.77 12.4C27.46 12.28 25.43 13.48 25.19 13.65C33.06 8.37 41.42 6 49.94 6L50 6C58.56 6 66.89 8.37 74.81 13.65C74.56 13.48 72.55 12.28 69.24 12.4C60.8 12.7 50 19 50 19L50 19.02Z")

    var body: some View {
        Canvas { g, box in
            g.scaleBy(x: box.width / 148, y: box.height / 148); g.translateBy(x: 24, y: 24)
            var edge = Path(); edge.circle(50, 50, 68)
            g.stroke(edge, with: .color(ring), lineWidth: 1.1 * 148 / box.width)
            g.fill(Self.mark, with: .color(light))
            g.stroke(Self.mark, with: .color(ring), style: .init(lineWidth: 1.1 * 55 / box.width, lineJoin: .round))
        }
        .frame(width: size, height: size).accessibilityHidden(true)
    }
}
