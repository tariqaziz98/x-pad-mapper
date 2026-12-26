import PaddleCore
import SwiftUI

/// Everything that is about to change, grouped by profile: where it is, what it was, what it becomes.
struct ChangeList: View {
    @Environment(\.colorScheme) private var scheme
    let changes: [SettingChange]
    private static let row: CGFloat = 60, header: CGFloat = 27, tallest: CGFloat = 340

    private var profiles: [Int] { Set(changes.map(\.profile)).sorted() }

    var body: some View {
        let height = CGFloat(changes.count) * Self.row + CGFloat(profiles.count) * Self.header
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(profiles, id: \.self) { p in
                    VStack(alignment: .leading, spacing: 0) {
                        Text("Profile \(p)").font(.small).foregroundStyle(Color(scheme.palette.muted)).frame(height: 26).accessibilityAddTraits(.isHeader)
                        Rectangle().fill(Color(scheme.palette.hair)).frame(height: 1)
                    }
                    .frame(height: Self.header, alignment: .top)
                    ForEach(changes.filter { $0.profile == p }) { ChangeRow(change: $0).frame(height: Self.row) }
                }
            }
            .padding(.trailing, 18)
        }
        // Room for the scroll bar beside the text.
        .padding(.trailing, -18)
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
            Locator(kind: change.kind).frame(width: 60, height: 43)
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(.strong)
                Text(place).font(.small).foregroundStyle(Color(p.muted))
            }
            .frame(width: 118, alignment: .leading)
            side(isNew: false).foregroundStyle(Color(p.muted))
            Path(drawing: "M1 6H22M17.5 1.5L22 6L17.5 10.5").stroke(Color(p.text), style: .init(lineWidth: 1.2, lineCap: .round, lineJoin: .round)).frame(width: 24, height: 12).padding(.trailing, 4)
            side(isNew: true)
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
        let color = Color(isNew ? scheme.palette.text : scheme.palette.muted)
        return HStack(spacing: 10) {
            Group {
                switch change.kind {
                case .paddle(_, let from, let to): LineIcon(kind: .button(isNew ? to : from), color: color, weight: isNew ? 1.4 : 1.1)
                case .color(let from, let to): LightIcon(light: Color(isNew ? to : from), ring: color)
                case .brightness(let from, let to): Gauge(percent: isNew ? to : from, isNew: isNew)
                }
            }
            .frame(width: 40, height: 40)
            if let words = words(isNew) { Text(words).font(isNew ? .strong : .normal).lineLimit(2).fixedSize(horizontal: false, vertical: true) }
        }
        .frame(width: 144, alignment: .leading)
    }

    /// The picture of A, B, X or Y already says it.
    private func words(_ isNew: Bool) -> String? {
        if case .paddle(_, let from, let to) = change.kind, (isNew ? to : from).label == nil { return nil }
        return isNew ? change.to : change.from
    }
}

// MARK: Diagrams

/// A small controller with the changed part picked out. Paddles are seen from behind, as on the main screen.
private struct Locator: View {
    @Environment(\.colorScheme) private var scheme
    let kind: SettingChange.Kind

    var body: some View {
        let p = scheme.palette
        Canvas { context, size in
            var g = context
            g.translateBy(x: 1, y: 1)
            let w = size.width - 2, h = size.height - 3
            func at(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x * w, y: y * h) }
            var body = Path()
            body.move(to: at(0.22, 0.10))
            body.addQuadCurve(to: at(0.78, 0.10), control: at(0.5, 0.04))
            body.addCurve(to: at(0.985, 0.80), control1: at(0.92, 0.12), control2: at(0.99, 0.52))
            body.addCurve(to: at(0.70, 0.70), control1: at(0.97, 1.08), control2: at(0.80, 0.98))
            body.addQuadCurve(to: at(0.30, 0.70), control: at(0.5, 0.60))
            body.addCurve(to: at(0.015, 0.80), control1: at(0.20, 0.98), control2: at(0.03, 1.08))
            body.addCurve(to: at(0.22, 0.10), control1: at(0.01, 0.52), control2: at(0.08, 0.12))
            g.stroke(body, with: .color(Color(p.text)), lineWidth: 1.1)

            if case .paddle(let changed, _, _) = kind {
                for n in 1...4 {
                    let left = n < 3, upper = n % 2 == 1
                    var line = Path()
                    line.move(to: at(left ? 0.43 : 0.57, upper ? 0.38 : 0.54))
                    line.addLine(to: at(left ? 0.34 : 0.66, upper ? 0.38 : 0.54))
                    line.addLine(to: at(left ? 0.29 : 0.71, upper ? 0.50 : 0.84))
                    let on = n == changed
                    g.stroke(line, with: .color(Color(on ? p.text : p.quiet)), style: .init(lineWidth: on ? 4 : 1.2, lineCap: .round, lineJoin: .round))
                }
            } else {
                let c = at(0.5, 0.26), r: CGFloat = 4.5
                for (x, y) in [(0.25, 0.34), (0.60, 0.52)] { g.stroke(Path(ellipseIn: CGRect(x: x * w - 4, y: y * h - 4, width: 8, height: 8)), with: .color(Color(p.quiet)), lineWidth: 1.2) }
                g.fill(Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2)), with: .color(Color(p.text)))
            }
        }
    }
}

/// How bright, as part of a circle.
private struct Gauge: View {
    @Environment(\.colorScheme) private var scheme
    let percent: Int
    let isNew: Bool
    var body: some View {
        let p = scheme.palette
        ZStack {
            Circle().stroke(Color(p.quiet), lineWidth: 1)
            Circle().trim(from: 0, to: Double(percent) / 100).stroke(Color(isNew ? p.text : p.muted), lineWidth: 2.5).rotationEffect(.degrees(-90))
        }
        .frame(width: 26, height: 26)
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
                .font(.heading).accessibilityAddTraits(.isHeader)
            ChangeList(changes: changes)
            HStack(spacing: 10) {
                Button("Discard changes") { model.sheet = nil; model.revert() }
                Spacer(minLength: 24)
                Button("Keep editing") { model.sheet = nil }.keyboardShortcut(.cancelAction)
                Button("Save to controller") { model.sheet = nil; model.save() }
                    .buttonStyle(PillStyle()).keyboardShortcut(.defaultAction).disabled(!model.canSave)
            }
            .buttonStyle(PillStyle(quiet: true))
        }
        .modifier(SheetLook())
    }
}

struct RestoreSheet: View {
    @Environment(\.colorScheme) private var scheme
    let model: AppModel
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Restore the original settings?").font(.heading).accessibilityAddTraits(.isHeader)
            if !model.restoreNeeded {
                Text("The controller already matches the backup.").font(.normal).foregroundStyle(Color(scheme.palette.muted))
            } else {
                Text("This puts back all three profiles as they were on \((model.backup?.savedAt ?? .now).formatted(date: .long, time: .shortened)). Unsaved changes are removed.")
                    .font(.normal).foregroundStyle(Color(scheme.palette.muted))
                    .fixedSize(horizontal: false, vertical: true)
                if model.restoreChanges.isEmpty { Text("Only settings this app doesn't show are different.").font(.normal) }
                else { ChangeList(changes: model.restoreChanges) }
            }
            HStack(spacing: 10) {
                Spacer()
                Button(model.restoreNeeded ? "Cancel" : "Close") { model.sheet = nil }.keyboardShortcut(.cancelAction)
                if model.restoreNeeded {
                    Button("Restore backup") { model.sheet = nil; model.restore() }
                        .buttonStyle(PillStyle()).keyboardShortcut(.defaultAction).disabled(!model.canRestore)
                }
            }
            .buttonStyle(PillStyle(quiet: true))
        }
        .modifier(SheetLook())
    }
}

/// Asks before unsaved work is lost.
struct QuitSheet: View {
    @Environment(\.colorScheme) private var scheme
    let model: AppModel
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Quit without saving?").font(.heading).accessibilityAddTraits(.isHeader)
            Text("Your unsaved changes will be lost.").font(.normal).foregroundStyle(Color(scheme.palette.muted))
            HStack(spacing: 10) {
                Spacer()
                Button("Quit without saving") { leave() }.buttonStyle(PillStyle(quiet: true))
                Button("Keep editing") { model.sheet = nil }.buttonStyle(PillStyle()).keyboardShortcut(.defaultAction)
            }
        }
        .modifier(SheetLook(width: 420))
        .onExitCommand { model.sheet = nil }
    }

    private func leave() {
        model.sheet = nil
        model.quitsAnyway = true
        // Once this window is gone: an app can't quit while one is open.
        // Not through the main queue: quitting waits for work on that queue, so it would wait for itself and hang.
        NSApp.perform(#selector(NSApplication.terminate(_:)), with: nil, afterDelay: 0.4)
    }
}

private struct SheetLook: ViewModifier {
    @Environment(\.colorScheme) private var scheme
    var width: CGFloat = 596
    func body(content: Content) -> some View {
        content
            .padding(24)
            .frame(width: width)
            .foregroundStyle(Color(scheme.palette.text))
            .tint(Color(scheme.palette.text))
            .presentationBackground(Color(scheme.palette.window))
    }
}
