import PaddleCore
import SwiftUI

struct MainView: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Bindable var model: AppModel
    @State private var turning = false
    @State private var fullScreen = false
    @State private var showsColors = false

    private var ready: Bool { model.phase == .ready }
    /// The editor shows once the welcome animation is half done.
    private var editing: Bool { ready && model.isRevealed }

    var body: some View {
        GeometryReader { g in
            let layout = Layout(size: g.size)
            ZStack(alignment: .topLeading) {
                if let party = model.party { ConfettiView(size: g.size) { model.endParty(party) }.id(party) }
                stage
                if !ready { ConnectPanel(model: model).frame(width: g.size.width).padding(.top, layout.connectTop).transition(.opacity) }
                if editing {
                    editor(layout).transition(.opacity)
                }
                message(layout)
            }
            .animation(.easeOut(duration: 0.2), value: ready)
        }
        .ignoresSafeArea(edges: .top)
        .foregroundStyle(Color(scheme.palette.text))
        .tint(Color(scheme.palette.text))
        .background(Color(scheme.palette.window))
        .navigationTitle("X-Pad Mapper")
        .navigationSubtitle(model.isSample ? "Sample controller" : "")
        .toolbar { toolbar }
        // In full screen macOS puts the top bar in a window of its own, with a gray background, so give it the app's color.
        // This works only together with the window's own color, set in `AppDelegate.setUpWindow`.
        // In a normal window it stays clear, so it never covers the drawing.
        .toolbarBackground(Color(scheme.palette.window), for: .windowToolbar)
        .toolbarBackgroundVisibility(fullScreen ? .visible : .hidden, for: .windowToolbar)
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.willEnterFullScreenNotification)) { _ in fullScreen = true }
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didExitFullScreenNotification)) { _ in fullScreen = false }
        .sheet(isPresented: showing(.save)) { SaveSheet(model: model) }
        .sheet(isPresented: showing(.restore)) { RestoreSheet(model: model) }
        .sheet(isPresented: showing(.quit)) { QuitSheet(model: model) }
        .onChange(of: model.face) { showsColors = false }
        .onChange(of: model.sheet) { showsColors = false }
        .onChange(of: model.phase) { showsColors = false }
    }

    private func showing(_ s: AppModel.Sheet) -> Binding<Bool> {
        Binding { model.sheet == s } set: { on in if on { model.sheet = s } else if model.sheet == s { model.sheet = nil } }
    }

    private var stage: some View {
        LineStage(
            face: $model.face,
            selectedPaddle: ready ? model.paddle : nil,
            light: !ready ? nil : model.isGreeting ? AppModel.greetingGreen : model.current?.color.displayRGB,
            brightness: model.isGreeting ? 100 : model.current?.brightness ?? 100,
            profile: ready ? model.profile : nil,
            held: editing ? model.held : [],
            interactive: editing,
            greeting: model.isGreeting,
            pick: { model.select(paddle: $0) },
            follow: { stage in model.stickMoved = { [weak stage] in stage?.tilt($0) } },
            // Can arrive while SwiftUI is updating, so apply it just after.
            turning: { t in DispatchQueue.main.async { turning = t } },
            halfway: { model.reveal() }
        )
        .accessibilityHidden(true)
    }

    private func editor(_ layout: Layout) -> some View {
        ZStack(alignment: .topLeading) {
            if model.face == .back {
                PaddleLabels(model: model, layout: layout)
                    .opacity(turning ? 0 : 1)
                    .animation(reduceMotion ? nil : .easeOut(duration: 0.15), value: turning)
                    // A touch later than the rest, so the lines meet paddles that have nearly landed.
                    .transition(.opacity.animation(.easeOut(duration: 0.4).delay(reduceMotion ? 0 : 0.25)))
            }
            SideTabs(face: $model.face).frame(width: layout.size.width).padding(.top, layout.sideTop)
            if showsColors {
                Color.clear.contentShape(.rect).onTapGesture { showsColors = false }.accessibilityHidden(true)
            }
            Group {
                if model.face == .back { MappingPanel(model: model, width: layout.panelWidth) }
                else { LightPanel(model: model, width: layout.panelWidth, showsColors: $showsColors) }
            }
            .opacity(model.isWriting ? 0.45 : 1)
            .disabled(model.isWriting || model.current == nil)
            .padding(.leading, Layout.inset).padding(.top, layout.panelTop)
        }
    }

    /// Something that just happened comes first, then what the app is waiting for, then anything worth knowing right now.
    private func message(_ layout: Layout) -> some View {
        let now = model.toast ?? model.status
        return ZStack {
            if let now, ready ? editing : model.toast != nil {
                ToastView(toast: now) { model.dismiss(now) }
                    .id(now.text)
                    .transition(reduceMotion ? .opacity : .opacity.combined(with: .offset(y: 10)))
            }
        }
        .frame(width: layout.size.width, height: layout.messageBottom, alignment: .bottom)
        .animation(.easeOut(duration: 0.2), value: now?.text)
    }

    @ToolbarContentBuilder private var toolbar: some ToolbarContent {
        // Always in place, so nothing shifts or reflows when they fade in.
        ToolbarItem(placement: .principal) { ProfileTabs(model: model).modifier(Appears(when: editing)) }
            .sharedBackgroundVisibility(.hidden)
        ToolbarItem(placement: .primaryAction) {
            HStack(spacing: 14) {
                BatteryView(battery: model.battery).modifier(Appears(when: editing && model.battery != nil))
                Menu {
                    Button("Restore backup…") { model.sheet = .restore }.disabled(!model.canRestore)
                    Button("Read settings again") { model.reload() }.disabled(model.isWriting)
                    if model.isSample { Button("Leave sample") { model.leaveSample() } }
                    Button("Credits") { About.show() }
                    Section("Firmware \(model.info?.firmware ?? "?")") {}
                } label: { Image(systemName: "ellipsis").font(.system(size: 15, weight: .medium)).frame(width: 28, height: 28).contentShape(.rect) }
                .menuStyle(.button).buttonStyle(ChoiceStyle(radius: 8)).menuIndicator(.hidden).fixedSize()
                .accessibilityLabel("More").help("More")
                .modifier(Appears(when: editing))
                Button("Save") { model.sheet = .save }
                    .buttonStyle(PillStyle(height: 30))
                    .disabled(!model.canSave)
                    .help("Review and save to the controller")
                    .modifier(Appears(when: editing))
            }
        }
        .sharedBackgroundVisibility(.hidden)
    }
}

/// Each profile with one, two or three lights under its name, like the lights on the controller.
struct ProfileTabs: View {
    @Environment(\.colorScheme) private var scheme
    let model: AppModel

    var body: some View {
        HStack(spacing: 18) {
            ForEach(1...3, id: \.self) { n in
                let on = model.profile == n, edited = !model.changes(in: n).isEmpty, p = scheme.palette
                Button { model.select(profile: n) } label: {
                    VStack(spacing: 7) {
                        Text("Profile \(n)").font(on ? .strong : .normal).foregroundStyle(Color(on ? p.text : p.muted))
                        HStack(spacing: 4) {
                            ForEach(1...3, id: \.self) { i in
                                Rectangle().fill(Color(i <= n ? (on ? p.text : p.muted) : p.hair)).frame(width: 18, height: on ? 1.5 : 1)
                            }
                        }
                        .frame(height: 1.5)
                    }
                    .frame(width: 76, height: 38)
                    .overlay(alignment: .topTrailing) { if edited { Circle().frame(width: 5, height: 5).padding(.top, 8).padding(.trailing, 5) } }
                }
                .buttonStyle(ChoiceStyle(radius: 8, quiet: on))
                .accessibilityLabel("Profile \(n)\(edited ? ", has unsaved changes" : "")")
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .fixedSize()
        .accessibilityElement(children: .contain).accessibilityLabel("Profiles")
    }
}

/// The controller's battery: a rough percentage inside, so it never depends on color.
struct BatteryView: View {
    @Environment(\.colorScheme) private var scheme
    let battery: Battery?

    var body: some View {
        HStack(spacing: 7) {
            if let b = battery {
                if b.isCharging {
                    Path(drawing: "M5.4 1L1 8H4.2L3.6 13L8 6H4.8Z").stroke(style: .init(lineWidth: 1, lineJoin: .round)).frame(width: 9, height: 14)
                }
                HStack(spacing: 1) {
                    Text(b.short).font(.system(size: 11, weight: .medium)).monospacedDigit()
                        .frame(width: 40, height: 16).padding(.bottom, 3)
                        .overlay(alignment: .bottomLeading) { Rectangle().fill(Color(color(b.level))).frame(width: 34 * CGFloat(b.percent) / 100, height: 1.5).padding(3) }
                        .overlay { RoundedRectangle(cornerRadius: 5).strokeBorder() }
                    Rectangle().frame(width: 1, height: 6)
                }
            }
        }
        .fixedSize()
        .help(battery.map { "Controller battery: \($0.text). The controller reports only four levels, so this is an estimate." } ?? "")
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Controller battery")
        .accessibilityValue(battery?.text ?? "")
    }

    private func color(_ l: Battery.Level) -> RGB {
        let p = scheme.palette
        return switch l {
        case .critical: p.empty
        case .low: p.low
        case .medium, .full: p.charged
        }
    }
}

/// Fades a control in and out while keeping its place. Out means unreachable too.
struct Appears: ViewModifier {
    let when: Bool
    func body(content: Content) -> some View {
        content.opacity(when ? 1 : 0).allowsHitTesting(when).accessibilityHidden(!when).disabled(!when)
    }
}

struct SideTabs: View {
    @Environment(\.colorScheme) private var scheme
    @Binding var face: AppModel.Face

    var body: some View {
        HStack(spacing: 10) {
            tab("Front", .front, .front, help: "The light")
            tab("Back", .back, .back, help: "The paddles")
        }
        .accessibilityElement(children: .contain).accessibilityLabel("Side")
    }

    private func tab(_ name: String, _ side: AppModel.Face, _ icon: LineIcon.Kind, help: String) -> some View {
        let on = face == side, color = Color(on ? scheme.palette.text : scheme.palette.muted)
        return Button { face = side } label: {
            VStack(spacing: 2) {
                LineIcon(kind: icon, color: color)
                Text(name).font(on ? .smallStrong : .small).foregroundStyle(color)
            }
            .padding(.top, 3).frame(width: 60, height: 60, alignment: .top)
            .overlay { if on { RoundedRectangle(cornerRadius: 12).strokeBorder(Color(scheme.palette.text)) } }
        }
        .buttonStyle(ChoiceStyle(radius: 12, quiet: on))
        .help("\(help). You can also drag the controller.")
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

/// What each paddle does, joined to it by a thin line.
struct PaddleLabels: View {
    @Environment(\.colorScheme) private var scheme
    let model: AppModel
    let layout: Layout
    private static let width: CGFloat = 156

    var body: some View {
        let left = (layout.size.width - layout.calloutWidth) / 2, right = left + layout.calloutWidth, p = scheme.palette
        ZStack(alignment: .topLeading) {
            Canvas { g, _ in
                for n in 1...4 {
                    let on = model.paddle == n, y = layout.calloutTop + ruleY(n), end = layout.touch(n)
                    var line = Path()
                    line.move(to: CGPoint(x: n < 3 ? left : right, y: y))
                    line.addLine(to: CGPoint(x: n < 3 ? left + Self.width : right - Self.width, y: y))
                    line.addLine(to: end)
                    g.stroke(line, with: .color(Color(on ? p.text : p.quiet)), style: .init(lineWidth: on ? 1.5 : 1, lineJoin: .round))
                    let r: CGFloat = on ? 3.5 : 2.5, dot = Path(ellipseIn: CGRect(x: end.x - r, y: end.y - r, width: 2 * r, height: 2 * r))
                    g.fill(dot, with: .color(Color(on ? p.window : p.muted)))
                    g.stroke(dot, with: .color(Color(on ? p.text : p.muted)), lineWidth: 1.5)
                }
            }
            .allowsHitTesting(false).accessibilityHidden(true)
            ForEach(1...4, id: \.self) { n in
                label(n).offset(x: n < 3 ? left : right - Self.width, y: layout.calloutTop + ruleY(n) - 44)   // 4 above the rule
            }
            ForEach([("Right hand", true), ("Left hand", false)], id: \.0) { hand, isLeft in
                Text(hand).font(.small).foregroundStyle(Color(p.muted)).frame(width: Self.width, height: 15, alignment: isLeft ? .leading : .trailing)
                    .offset(x: isLeft ? left : right - Self.width, y: layout.calloutTop).accessibilityHidden(true)
            }
        }
        .accessibilityElement(children: .contain).accessibilityLabel("Paddles")
    }

    /// The rule under each label, measured from the top of the labels.
    private func ruleY(_ n: Int) -> CGFloat { n % 2 == 1 ? 88 : 164 }

    private func label(_ n: Int) -> some View {
        let target = model.current?.paddles[n - 1], on = model.paddle == n, changed = model.paddleChanged(n), p = scheme.palette
        return Button { model.select(paddle: n) } label: {
            HStack(spacing: 0) {
                HStack(spacing: 5) {
                    Text("P\(n)").font(on ? .smallStrong : .small).foregroundStyle(Color(on ? p.text : p.muted))
                    if changed { Circle().frame(width: 5, height: 5) }
                }
                Spacer(minLength: 0)
                HStack(spacing: 6) {
                    if let target {
                        LineIcon(kind: .button(target), size: 28, color: Color(p.text))
                        if let name = target.label { Text(name).font(.system(size: 15, weight: on ? .medium : .regular)) }
                    } else { Text("?") }
                }
                .flipped(n > 2)
            }
            .flipped(n > 2)
            .frame(width: Self.width, height: 40)
        }
        .buttonStyle(ChoiceStyle(radius: 8, outset: 10))
        .accessibilityLabel("P\(n), \(n < 3 ? "right" : "left") hand, \(n % 2 == 1 ? "upper" : "lower") paddle")
        .accessibilityValue("Acts as \(target?.spokenName ?? "unknown")\(changed ? ", not saved" : "")")
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

private extension View {
    /// Mirrors the order in a row, for the labels on the right. Flipping twice puts a part back as it was.
    func flipped(_ on: Bool) -> some View { modifier(Flip(on: on)) }
}
private struct Flip: ViewModifier {
    @Environment(\.layoutDirection) private var direction
    let on: Bool
    func body(content: Content) -> some View {
        content.environment(\.layoutDirection, on ? (direction == .leftToRight ? .rightToLeft : .leftToRight) : direction)
    }
}

/// A named set of choices under a thin rule.
struct ChoiceGroup<Content: View>: View {
    @Environment(\.colorScheme) private var scheme
    let name: String
    let width: CGFloat
    var spoken: String?
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(name).font(.small).foregroundStyle(Color(scheme.palette.muted)).frame(height: 20, alignment: .topLeading).fixedSize().accessibilityHidden(true)
            Rectangle().fill(Color(scheme.palette.hair)).frame(height: 1)
            content.frame(width: width, height: 61).padding(.top, 8)
        }
        .frame(width: width, height: Layout.panelHeight, alignment: .topLeading)
        .accessibilityElement(children: .contain).accessibilityLabel(spoken ?? name)
    }
}

struct MappingPanel: View {
    @Environment(\.colorScheme) private var scheme
    let model: AppModel
    let width: CGFloat

    var body: some View {
        let gap: CGFloat = width < 900 ? 18 : 28, unit = (width - gap * 5) / 14.6, cell = min(58, unit.rounded(.down))
        HStack(alignment: .top, spacing: gap) {
            group("Buttons", unit * 4, [.a, .b, .x, .y], cell)
            group("D-pad", unit * 4, [.dpadUp, .dpadDown, .dpadLeft, .dpadRight], cell)
            group("Bumpers", unit * 2, [.lb, .rb], cell)
            group("Stick clicks", unit * 2, [.leftStick, .rightStick], cell)
            ChoiceGroup(name: "", width: unit, spoken: "Off") { key(.off, unit) }
            ChoiceGroup(name: "On controller", width: unit * 1.6) { pressKey(unit * 1.6) }
        }
        .frame(width: width, alignment: .leading)
    }

    private func group(_ name: String, _ w: CGFloat, _ buttons: [ButtonCode], _ cell: CGFloat) -> some View {
        ChoiceGroup(name: name, width: w) {
            HStack(spacing: 0) {
                ForEach(Array(buttons.enumerated()), id: \.element) { i, b in
                    if i > 0 { Spacer(minLength: 0) }
                    key(b, cell)
                }
            }
        }
    }

    private func key(_ b: ButtonCode, _ w: CGFloat) -> some View {
        let now = model.current?.paddles[model.paddle - 1] == b, on = now && !model.listening, p = scheme.palette
        return Button { model.assign(b) } label: {
            choice(.button(b), Self.short(b), width: w, on: on)
                .background(Color(on ? p.text : p.tint).opacity(now ? 1 : 0), in: .rect(cornerRadius: 10))
        }
        .buttonStyle(ChoiceStyle(quiet: now))
        .help(b.name)
        .accessibilityLabel(b.spokenName)
        .accessibilityAddTraits(now ? .isSelected : [])
    }

    /// One more way to choose: press the button on the real controller.
    private func pressKey(_ w: CGFloat) -> some View {
        let on = model.listening
        return Button { model.toggleListening() } label: {
            choice(.press, on ? "Cancel" : "Press", width: w, on: on)
                .background(Color(scheme.palette.text).opacity(on ? 1 : 0), in: .rect(cornerRadius: 10))
        }
        .buttonStyle(ChoiceStyle(quiet: on))
        .keyboardShortcut(on ? .cancelAction : nil)
        .disabled(!model.canListen)
        .help(on ? "Stop waiting (Esc)" : "Set P\(model.paddle) by pressing a button on the controller")
        .accessibilityLabel(on ? "Cancel" : "Set P\(model.paddle) by pressing a button on the controller")
    }

    private func choice(_ icon: LineIcon.Kind, _ name: String?, width: CGFloat, on: Bool) -> some View {
        let color = Color(on ? scheme.palette.window : scheme.palette.text)
        return VStack(spacing: 2) {
            LineIcon(kind: icon, color: color)
            if let name { Text(name).font(on ? .smallStrong : .small).foregroundStyle(color).fixedSize() }
        }
        .padding(.top, name == nil ? 0 : 4)
        .frame(width: width, height: 61, alignment: name == nil ? .center : .top)
    }

    /// The group already says "D-pad" or "Stick clicks". A, B, X and Y need no words.
    private static func short(_ b: ButtonCode) -> String? {
        switch b {
        case .dpadUp: "Up"
        case .dpadDown: "Down"
        case .dpadLeft: "Left"
        case .dpadRight: "Right"
        case .leftStick: "Left"
        case .rightStick: "Right"
        default: b.label
        }
    }
}

struct LightPanel: View {
    @Environment(\.colorScheme) private var scheme
    let model: AppModel
    let width: CGFloat
    @Binding var showsColors: Bool
    @State private var hexText = ""
    @State private var hexIsBad = false
    @FocusState private var editingHex: Bool

    static let swatches: [(String, ProfileColor)] = [
        ("White", .standard), ("Red", .custom(RGB(0xFF, 0x20, 0x20))), ("Orange", .custom(RGB(0xFF, 0x7A, 0x00))),
        ("Yellow", .custom(RGB(0xFF, 0xD0, 0x00))), ("Green", .custom(RGB(0x20, 0xE0, 0x40))), ("Teal", .custom(RGB(0x00, 0xD8, 0xC0))),
        ("Blue", .custom(RGB(0x20, 0x60, 0xFF))), ("Purple", .custom(RGB(0x9A, 0x30, 0xFF))), ("Pink", .custom(RGB(0xFF, 0x40, 0xB0))),
    ]
    private var color: ProfileColor { model.current?.color ?? .standard }
    private var name: String { Self.swatches.first { $0.1 == color }?.0 ?? "Custom" }

    var body: some View {
        let gap: CGFloat = width < 900 ? 18 : 28, room = width - 3 * gap - 100 - 72, bar = (room * 0.68).rounded(), p = scheme.palette
        HStack(alignment: .top, spacing: gap) {
            ChoiceGroup(name: "Color", width: bar) { ColorLine(color: color.displayRGB, name: name) { model.setColor(.custom($0)) } }
            ChoiceGroup(name: "Color code", width: 100) {
                TextField("Color code", text: $hexText, prompt: Text("#FFFFFF").foregroundStyle(Color(p.muted)))
                    .labelsHidden().textFieldStyle(.plain).font(.normal).multilineTextAlignment(.center)
                    .focused($editingHex).padding(.horizontal, 6)
                    .frame(width: 100, height: 32)
                    .overlay { RoundedRectangle(cornerRadius: 8).strokeBorder(Color(hexIsBad ? p.error : editingHex ? p.text : p.edge), lineWidth: hexIsBad || editingHex ? 1.5 : 1) }
                    .contentShape(.rect).onTapGesture { editingHex = true }
                    .help("Six digits, 0–9 and A–F, such as #2060FF")
                    .accessibilityLabel("Color code").accessibilityHint("Six digits, 0 to 9 and A to F")
                    .onSubmit(applyHex)
                    .onChange(of: editingHex) { _, now in if !now { applyHex() } }
                    .onChange(of: hexText) { if hexIsBad, RGB(hex: hexText) != nil { hexIsBad = false } }
            }
            ChoiceGroup(name: "More colors", width: 72) {
                Button { showsColors.toggle() } label: {
                    LightChoice(name: name, color: color.displayRGB, isOn: showsColors, width: 72)
                }
                .buttonStyle(ChoiceStyle(quiet: showsColors))
                .accessibilityLabel("More colors").accessibilityValue(name)
                .overlay(alignment: .bottomLeading) {
                    if showsColors { MoreColors(model: model, color: color) { showsColors = false }.fixedSize().offset(y: -112).transition(.opacity) }
                }
                .animation(.easeOut(duration: 0.12), value: showsColors)
            }
            .zIndex(1)
            ChoiceGroup(name: "Brightness", width: room - bar) {
                BrightnessLine(value: model.current?.brightness ?? 100) { model.setBrightness($0) }
            }
        }
        .onChange(of: color, initial: true) { syncHex() }
        .onChange(of: model.profile) { syncHex() }
    }

    private func syncHex() { hexIsBad = false; if case .custom(let c) = color { hexText = c.hex } else { hexText = "" } }
    private func applyHex() {
        if let c = RGB(hex: hexText) { hexIsBad = false; hexText = c.hex; if color != .custom(c) { model.setColor(.custom(c)) } }
        else if hexText.isEmpty { syncHex() }
        else { hexIsBad = true; model.show(.error, "Use 6 digits, 0–9 and A–F.") }
    }
}

/// A color shown as the light it makes, with its name.
private struct LightChoice: View {
    @Environment(\.colorScheme) private var scheme
    let name: String
    let color: RGB
    let isOn: Bool
    let width: CGFloat
    var body: some View {
        VStack(spacing: 4) {
            LightIcon(light: Color(color), ring: Color(scheme.palette.text))
            Text(name).font(isOn ? .smallStrong : .small)
        }
        .padding(.top, 5).frame(width: width, height: 61, alignment: .top)
        .overlay { if isOn { RoundedRectangle(cornerRadius: 10).strokeBorder(Color(scheme.palette.text)) } }
    }
}

/// Nine ready colors above their button.
private struct MoreColors: View {
    @Environment(\.colorScheme) private var scheme
    let model: AppModel
    let color: ProfileColor
    let close: () -> Void
    var body: some View {
        VStack(spacing: 4) {
            ForEach(0..<3, id: \.self) { row in
                HStack(spacing: 4) {
                    ForEach(LightPanel.swatches[row * 3..<row * 3 + 3], id: \.0) { name, c in
                        Button { model.setColor(c); close() } label: { LightChoice(name: name, color: c.displayRGB, isOn: c == color, width: 56) }
                            .buttonStyle(ChoiceStyle(quiet: c == color))
                            .accessibilityLabel(name).accessibilityAddTraits(c == color ? .isSelected : [])
                    }
                }
            }
        }
        .padding(8)
        .background(Color(scheme.palette.window), in: .rect(cornerRadius: 16))
        .overlay { RoundedRectangle(cornerRadius: 16).strokeBorder(Color(scheme.palette.text)) }
        .background { Button("Close", action: close).keyboardShortcut(.cancelAction).opacity(0).accessibilityHidden(true) }
        .accessibilityElement(children: .contain).accessibilityLabel("More colors")
        .accessibilityAction(.escape, close)
    }
}

/// A thin line with a round handle. Works with the mouse, the arrow keys and VoiceOver.
private struct HandleLine<Track: View>: View {
    @Environment(\.colorScheme) private var scheme
    /// Where the handle is, 0 to 1. Nil hides it.
    let at: Double?
    let fill: Color
    let step: Double
    let set: (Double) -> Void
    @ViewBuilder let track: Track
    @FocusState private var focused: Bool

    var body: some View {
        GeometryReader { g in
            let room = g.size.width - 24
            ZStack(alignment: .leading) {
                track
                if let at {
                    Circle().fill(Color(scheme.palette.window))
                        .overlay { Circle().strokeBorder(Color(scheme.palette.text), lineWidth: 1.2) }
                        .overlay { Circle().fill(fill).padding(5) }
                        .overlay { if focused { Circle().stroke(Color(scheme.palette.text), lineWidth: 2).padding(-3) } }
                        .frame(width: 24, height: 24).offset(x: room * at)
                }
            }
            .frame(height: 24).frame(maxHeight: .infinity)
        }
        .overlay { MouseLine { x, w in set(min(max((x - 12) / max(1, w - 24), 0), 1)) } }
        .focusable().focusEffectDisabled().focused($focused)
        .onKeyPress(keys: [.leftArrow, .rightArrow, .upArrow, .downArrow], phases: [.down, .repeat]) { k in
            nudge(k.key == .leftArrow || k.key == .downArrow ? -1 : 1); return .handled
        }
        .accessibilityElement(children: .ignore)
        .accessibilityAdjustableAction { nudge($0 == .increment ? 1 : -1) }
    }
    private func nudge(_ way: Double) { set(min(max((at ?? 0) + way * step, 0), 1)) }
}

/// Reports where the mouse is while its button is down. Works on the first click, even when another app is in front, like the buttons.
private struct MouseLine: NSViewRepresentable {
    let moved: (_ x: CGFloat, _ width: CGFloat) -> Void
    final class Area: NSView {
        var moved: (CGFloat, CGFloat) -> Void = { _, _ in }
        var enabled = true
        override var mouseDownCanMoveWindow: Bool { false }
        override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
        override func mouseDown(with e: NSEvent) { report(e) }
        override func mouseDragged(with e: NSEvent) { report(e) }
        private func report(_ e: NSEvent) { if enabled { moved(convert(e.locationInWindow, from: nil).x, bounds.width) } }
    }
    func makeNSView(context: Context) -> Area { let v = Area(); v.setAccessibilityElement(false); return v }
    func updateNSView(_ v: Area, context: Context) { v.moved = moved; v.enabled = context.environment.isEnabled }
}

/// Every strong color in a row. White and gray have no place on it, so then there is no handle.
private struct ColorLine: View {
    let color: RGB
    let name: String
    let set: (RGB) -> Void
    var body: some View {
        HandleLine(at: color.hue, fill: Color(color), step: 1.0 / 60) { set(RGB(hue: $0)) } track: {
            Capsule().fill(LinearGradient(colors: (0...6).map { Color(RGB(hue: Double($0) / 6)) }, startPoint: .leading, endPoint: .trailing)).frame(height: 3)
        }
        .help("Drag to choose a color")
        .accessibilityLabel("Color").accessibilityValue(name == "Custom" ? color.hex : name)
    }
}

private struct BrightnessLine: View {
    @Environment(\.colorScheme) private var scheme
    let value: Int
    let set: (Int) -> Void
    var body: some View {
        HandleLine(at: Double(value) / 100, fill: Color(scheme.palette.text), step: 0.05) { set(Int(($0 * 100).rounded())) } track: {
            GeometryReader { g in
                Rectangle().fill(Color(scheme.palette.muted)).frame(height: 1).frame(maxHeight: .infinity)
                Rectangle().frame(width: (g.size.width - 24) * Double(value) / 100, height: 2).frame(maxHeight: .infinity)
            }
        }
        .help("Brightness: \(value)%")
        .accessibilityLabel("Brightness").accessibilityValue("\(value) percent")
    }
}

struct ConnectPanel: View {
    @Environment(\.colorScheme) private var scheme
    let model: AppModel

    var body: some View {
        VStack(spacing: 0) {
            Text(title).font(.heading).frame(height: 23).accessibilityAddTraits(.isHeader)
            Text(message).font(.normal).foregroundStyle(Color(scheme.palette.muted)).multilineTextAlignment(.center)
                .frame(maxWidth: 560).fixedSize(horizontal: false, vertical: true).padding(.top, 4)
            Group {
                switch model.phase {
                case .needsHelper(let waiting):
                    Button(waiting ? "Open System Settings" : "Turn on helper") { model.turnOnHelper() }.buttonStyle(PillStyle())
                case .failed:
                    Button("Try again") { model.retry() }.buttonStyle(PillStyle())
                case .searching:
                    if model.canTrySample { Button("Try a sample controller") { model.trySample() }.buttonStyle(PillStyle(quiet: true)) }
                case .connecting, .ready:
                    Working()
                }
            }
            .padding(.top, 14)
        }
    }

    private var title: String {
        switch model.phase {
        case .searching(true): "Your controller is on Bluetooth"
        case .searching: "Plug in your Elite Series 2"
        case .needsHelper(true): "Approve the helper"
        case .needsHelper: "One approval needed"
        case .failed: "Couldn't connect"
        case .connecting, .ready: "Reading your controller"
        }
    }

    private var message: String {
        switch model.phase {
        case .searching(true): "Plug it in with a USB data cable to change its settings."
        case .searching: model.notice ?? "Use a USB data cable. Some cables only charge."
        case .needsHelper(true): "In System Settings, under Login Items & Extensions, switch on X-Pad Mapper."
        case .needsHelper: "macOS holds the controller, so a small helper borrows it while this app is open. You approve it once."
        case .failed(let why): why
        case .connecting, .ready: "Nothing is changed."
        }
    }
}
