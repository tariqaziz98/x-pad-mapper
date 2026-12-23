import PaddleCore
import SwiftUI

/// Everything that is about to change, grouped by profile: where it is, what it was, what it becomes.
struct ChangeList: View {
    @Environment(\.colorScheme) private var scheme
    let changes: [SettingChange]
    private static let row: CGFloat = 60, header: CGFloat = 34, tallest: CGFloat = 340

    private var profiles: [Int] { Set(changes.map(\.profile)).sorted() }

    var body: some View {
        let height = CGFloat(changes.count) * Self.row + CGFloat(profiles.count) * Self.header
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(profiles, id: \.self) { p in
                    Text("Profile \(p)").font(.headline).accessibilityAddTraits(.isHeader)
                        .frame(height: Self.header, alignment: .center)
                    ForEach(changes.filter { $0.profile == p }) { ChangeRow(change: $0).frame(height: Self.row) }
                }
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(height > Self.tallest ? .visible : .never)
        .frame(height: min(height, Self.tallest))
    }
}

private struct ChangeRow: View {
    @Environment(\.colorScheme) private var scheme
    let change: SettingChange

    var body: some View {
        let p = scheme.palette
        HStack(spacing: 12) {
            Locator(kind: change.kind).frame(width: 58, height: 40)
            VStack(alignment: .leading, spacing: 1) {
                Text(title).fontWeight(.semibold)
                Text(place).font(.callout).foregroundStyle(Color(p.muted))
            }
            .frame(width: 118, alignment: .leading)
            side(isNew: false).foregroundStyle(Color(p.muted))
            Image(systemName: "arrow.right").font(.title3.weight(.semibold)).foregroundStyle(Color(p.accent)).frame(width: 28)
            side(isNew: true).fontWeight(.semibold)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(change.summary)
    }

    private var title: String {
        switch change.kind {
        case .paddle(let n, _, _): "Paddle P\(n)"
        case .color: "Light color"
        case .brightness: "Brightness"
        }
    }
    private var place: String {
        switch change.kind {
        case .paddle(let n, _, _): "\(n < 3 ? "Right" : "Left") hand, \(n % 2 == 1 ? "upper" : "lower")"
        case .color, .brightness: "Xbox button"
        }
    }

    private func side(isNew: Bool) -> some View {
        HStack(spacing: 10) {
            Group {
                switch change.kind {
                case .paddle(_, let from, let to): ButtonGlyph(code: isNew ? to : from, isNew: isNew)
                case .color(let from, let to): Swatch(color: isNew ? to : from)
                case .brightness(let from, let to): Gauge(percent: isNew ? to : from, isNew: isNew)
                }
            }
            .frame(width: 44, height: 40)
            Text(isNew ? change.to : change.from).lineLimit(2).fixedSize(horizontal: false, vertical: true)
        }
        .frame(width: 144, alignment: .leading)
    }
}

// MARK: Diagrams

/// A small controller with the changed part picked out. Paddles are seen from behind, as on the main screen.
private struct Locator: View {
    @Environment(\.colorScheme) private var scheme
    let kind: SettingChange.Kind

    var body: some View {
        let p = scheme.palette
        Canvas { g, size in
            let w = size.width, h = size.height
            func at(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x * w, y: y * h) }
            var body = Path()
            body.move(to: at(0.22, 0.10))
            body.addQuadCurve(to: at(0.78, 0.10), control: at(0.5, 0.04))
            body.addCurve(to: at(0.985, 0.80), control1: at(0.92, 0.12), control2: at(0.99, 0.52))
            body.addCurve(to: at(0.70, 0.70), control1: at(0.97, 1.08), control2: at(0.80, 0.98))
            body.addQuadCurve(to: at(0.30, 0.70), control: at(0.5, 0.60))
            body.addCurve(to: at(0.015, 0.80), control1: at(0.20, 0.98), control2: at(0.03, 1.08))
            body.addCurve(to: at(0.22, 0.10), control1: at(0.01, 0.52), control2: at(0.08, 0.12))
            g.fill(body, with: .color(Color(p.key)))
            g.stroke(body, with: .color(Color(p.leader)), lineWidth: 1)

            if case .paddle(let changed, _, _) = kind {
                for n in 1...4 {
                    let left = n < 3, upper = n % 2 == 1
                    var line = Path()
                    line.move(to: at(left ? 0.43 : 0.57, upper ? 0.38 : 0.54))
                    line.addLine(to: at(left ? 0.34 : 0.66, upper ? 0.38 : 0.54))
                    line.addLine(to: at(left ? 0.29 : 0.71, upper ? 0.50 : 0.84))
                    let on = n == changed
                    g.stroke(line, with: .color(Color(on ? p.accent : p.leader)), style: .init(lineWidth: on ? 4 : 2, lineCap: .round, lineJoin: .round))
                }
            } else {
                let c = at(0.5, 0.26), r: CGFloat = 4.5
                for (x, y) in [(0.25, 0.34), (0.60, 0.52)] { g.stroke(Path(ellipseIn: CGRect(x: x * w - 4, y: y * h - 4, width: 8, height: 8)), with: .color(Color(p.leader)), lineWidth: 1.5) }
                g.fill(Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2)), with: .color(Color(p.accent)))
            }
        }
    }
}

/// A drawing of the button a paddle acts as. The new one is filled.
private struct ButtonGlyph: View {
    @Environment(\.colorScheme) private var scheme
    let code: ButtonCode
    let isNew: Bool

    var body: some View {
        let p = scheme.palette
        let back = Color(isNew ? p.fill : p.key), front = Color(isNew ? p.onFill : p.text), edge = Color(isNew ? p.fill : p.leader)
        switch code {
        case .a, .b, .x, .y:
            Text(code.name).font(.title3.bold()).foregroundStyle(front)
                .frame(width: 34, height: 34).background(back, in: .circle).overlay { Circle().stroke(edge) }
        case .dpadUp, .dpadDown, .dpadLeft, .dpadRight:
            ZStack {
                Cross().fill(Color(p.key)).overlay { Cross().stroke(Color(p.leader)) }
                RoundedRectangle(cornerRadius: 3).fill(isNew ? Color(p.fill) : Color(p.muted)).frame(width: 13, height: 14)
                    .overlay { Image(systemName: "chevron.up").font(.system(size: 8, weight: .black)).foregroundStyle(Color(isNew ? p.onFill : p.window)) }
                    .offset(y: -11.5).rotationEffect(turn)
            }
            .frame(width: 37, height: 37)
        case .lb, .rb:
            let outer: CGFloat = 15, inner: CGFloat = 5
            let shape = UnevenRoundedRectangle(topLeadingRadius: code == .lb ? outer : inner, bottomLeadingRadius: inner, bottomTrailingRadius: inner, topTrailingRadius: code == .rb ? outer : inner)
            Text(code.name).font(.callout.bold()).foregroundStyle(front)
                .frame(width: 44, height: 26).background(back, in: shape).overlay { shape.stroke(edge) }
        case .leftStick, .rightStick:
            Text(code == .leftStick ? "L" : "R").font(.callout.bold()).foregroundStyle(front)
                .frame(width: 24, height: 24).background(back, in: .circle).overlay { Circle().stroke(edge) }
                .padding(5).overlay { Circle().stroke(Color(isNew ? p.fill : p.leader), lineWidth: 1.5) }
        case .off:
            Image(systemName: "nosign").font(.system(size: 28)).foregroundStyle(Color(isNew ? p.accent : p.muted))
        }
    }

    private var turn: Angle {
        switch code {
        case .dpadRight: .degrees(90)
        case .dpadDown: .degrees(180)
        case .dpadLeft: .degrees(270)
        default: .zero
        }
    }

    private struct Cross: Shape {
        func path(in r: CGRect) -> Path {
            let arm = r.width * 0.36
            let up = Path(roundedRect: CGRect(x: r.midX - arm / 2, y: r.minY, width: arm, height: r.height), cornerRadius: 3)
            return up.union(Path(roundedRect: CGRect(x: r.minX, y: r.midY - arm / 2, width: r.width, height: arm), cornerRadius: 3))
        }
    }
}

private struct Swatch: View {
    @Environment(\.colorScheme) private var scheme
    let color: RGB
    var body: some View {
        Circle().fill(Color(color)).overlay { Circle().stroke(Color(scheme.palette.leader)) }.frame(width: 32, height: 32)
    }
}

private struct Gauge: View {
    @Environment(\.colorScheme) private var scheme
    let percent: Int
    let isNew: Bool
    var body: some View {
        let p = scheme.palette
        ZStack {
            Circle().stroke(Color(p.key), lineWidth: 4)
            Circle().trim(from: 0, to: Double(percent) / 100)
                .stroke(Color(isNew ? p.accent : p.muted), style: .init(lineWidth: 4, lineCap: .round)).rotationEffect(.degrees(-90))
            Image(systemName: "sun.max.fill").font(.system(size: 12)).foregroundStyle(Color(isNew ? p.accent : p.muted))
        }
        .frame(width: 30, height: 30)
    }
}

// MARK: Windows

struct SaveSheet: View {
    @Environment(\.colorScheme) private var scheme
    let model: AppModel
    /// Kept from when the window opened, so the list doesn't empty while the window closes.
    @State private var changes: [SettingChange]

    init(model: AppModel) {
        self.model = model
        _changes = State(initialValue: model.changes)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(changes.count == 1 ? "Save this change?" : "Save these \(changes.count) changes?")
                .font(.title2.bold()).accessibilityAddTraits(.isHeader)
            ChangeList(changes: changes)
            HStack(spacing: 10) {
                Button("Discard changes") { model.sheet = nil; model.revert() }
                Spacer(minLength: 24)
                Button("Keep editing") { model.sheet = nil }.keyboardShortcut(.cancelAction)
                Button("Save to controller") { model.sheet = nil; model.save() }
                    .buttonStyle(PrimaryPill(height: 34)).keyboardShortcut(.defaultAction).disabled(!model.canSave)
            }
            .buttonStyle(PrimaryPill(quiet: true, height: 34))
        }
        .modifier(SheetLook())
    }
}

struct RestoreSheet: View {
    @Environment(\.colorScheme) private var scheme
    let model: AppModel
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Restore the original settings?").font(.title2.bold()).accessibilityAddTraits(.isHeader)
            if !model.restoreNeeded {
                Text("The controller already matches the backup.")
            } else {
                Text("This puts back all three profiles as they were on \((model.backup?.savedAt ?? .now).formatted(date: .long, time: .shortened)). Unsaved changes are removed.")
                    .fixedSize(horizontal: false, vertical: true)
                if model.restoreChanges.isEmpty { Text("Only settings this app doesn't show are different.") }
                else { ChangeList(changes: model.restoreChanges) }
            }
            HStack(spacing: 10) {
                Spacer()
                Button(model.restoreNeeded ? "Cancel" : "Close") { model.sheet = nil }.keyboardShortcut(.cancelAction)
                if model.restoreNeeded {
                    Button("Restore backup") { model.sheet = nil; model.restore() }
                        .buttonStyle(PrimaryPill(height: 34)).keyboardShortcut(.defaultAction).disabled(!model.canRestore)
                }
            }
            .buttonStyle(PrimaryPill(quiet: true, height: 34))
        }
        .modifier(SheetLook())
    }
}

private struct SheetLook: ViewModifier {
    @Environment(\.colorScheme) private var scheme
    func body(content: Content) -> some View {
        content
            .padding(24)
            .frame(width: 596)
            .foregroundStyle(Color(scheme.palette.text))
            .tint(Color(scheme.palette.fill))
            .presentationBackground(Color(scheme.palette.window))
    }
}
