import PaddleCore
import SwiftUI

struct MainView: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Bindable var model: AppModel
    @State private var anchors: [String: CGPoint] = [:]
    @State private var turning = false

    private var ready: Bool { model.phase == .ready }
    /// The editor shows once the welcome animation is half done.
    private var editing: Bool { ready && model.isRevealed }

    var body: some View {
        VStack(spacing: 0) {
            stage
            ZStack(alignment: .top) {
                if !ready { ConnectPanel(model: model).transition(.opacity) }
                else if editing {
                    Group { if model.face == .back { MappingPanel(model: model) } else { LightPanel(model: model) } }
                        .transition(.opacity)
                }
            }
            .animation(.easeOut(duration: 0.2), value: ready)
            .frame(maxWidth: .infinity)
            .frame(height: 118, alignment: .top)
            StatusLine(model: model).opacity(editing ? 1 : 0).frame(height: 44)
        }
        .padding(.horizontal, 24)
        .foregroundStyle(Color(scheme.palette.text))
        .tint(Color(scheme.palette.fill))
        .background {
            if let party = model.party {
                GeometryReader { g in ConfettiView(size: g.size) { model.endParty(party) }.id(party) }
            }
        }
        .background(Color(scheme.palette.window))
        .navigationTitle("X-Pad Mapper")
        .navigationSubtitle(model.isSample ? "Sample controller" : "")
        .toolbar { toolbar }
        .toolbarBackground(.hidden, for: .windowToolbar)
        .sheet(isPresented: showing(.save)) { SaveSheet(model: model) }
        .sheet(isPresented: showing(.restore)) { RestoreSheet(model: model) }
        .overlay(alignment: .top) {
            ZStack {
                if let t = model.toast {
                    ToastView(toast: t) { model.dismissToast() }
                        .id(t.id)
                        .transition(reduceMotion ? .opacity : .opacity.combined(with: .offset(y: -14)))
                }
            }
            .padding(.top, 44)
            .animation(.easeOut(duration: 0.2), value: model.toast)
        }
    }

    private func showing(_ s: AppModel.Sheet) -> Binding<Bool> {
        Binding { model.sheet == s } set: { on in if on { model.sheet = s } else if model.sheet == s { model.sheet = nil } }
    }

    private var stage: some View {
        ControllerStage(
            face: $model.face,
            selectedPaddle: ready ? model.paddle : nil,
            light: !ready ? nil : model.isGreeting ? AppModel.greetingGreen : model.current?.lightOnScreen,
            profile: ready ? model.profile : nil,
            held: editing ? model.held : [],
            interactive: editing,
            greeting: model.isGreeting,
            pick: { model.select(paddle: $0) },
            follow: { stage in model.stickMoved = { [weak stage] in stage?.tilt($0) } },
            anchors: { anchors = $0 },
            // Can arrive while SwiftUI is updating, so apply it just after.
            turning: { t in DispatchQueue.main.async { turning = t } },
            halfway: { model.reveal() }
        )
        .accessibilityHidden(true)
        .overlay {
            if editing, model.face == .back {
                PaddleLabels(model: model, anchors: anchors)
                    .opacity(turning ? 0 : 1)
                    .animation(reduceMotion ? nil : .easeOut(duration: 0.15), value: turning)
                    // A touch later than the rest, so the lines meet paddles that have nearly landed.
                    .transition(.opacity.animation(.easeOut(duration: 0.4).delay(reduceMotion ? 0 : 0.25)))
            }
        }
        .overlay(alignment: .top) {
            if editing {
                Picker("Side", selection: $model.face) {
                    Text("Front").tag(AppModel.Face.front)
                    Text("Back").tag(AppModel.Face.back)
                }
                .pickerStyle(.segmented).labelsHidden().fixedSize()
                .padding(.top, 12)
                .help("Front shows the light, back shows the paddles. You can also drag the controller.")
                .transition(.opacity)
            }
        }
    }

    @ToolbarContentBuilder private var toolbar: some ToolbarContent {
        // Always in place, so nothing shifts or reflows when they fade in.
        ToolbarItem(placement: .principal) {
            Picker("Profile", selection: Binding { model.profile } set: { model.select(profile: $0) }) {
                ForEach(1...3, id: \.self) { p in
                    let edited = !model.changes(in: p).isEmpty
                    Text(edited ? "Profile \(p) •" : "Profile \(p)")
                        .accessibilityLabel("Profile \(p)\(edited ? ", has unsaved changes" : "")")
                        .tag(p)
                }
            }
            .pickerStyle(.segmented)
            .modifier(Appears(when: editing))
        }
        .sharedBackgroundVisibility(.hidden)
        ToolbarItem(placement: .primaryAction) {
            Menu {
                Button("Restore backup…") { model.sheet = .restore }.disabled(!model.canRestore)
                Button("Read settings again") { model.reload() }.disabled(model.isWriting)
                if model.isSample { Button("Leave sample") { model.leaveSample() } }
                Button("Credits") { About.show() }
                Section("Firmware \(model.info?.firmware ?? "?")") {}
            } label: { Label("More", systemImage: "ellipsis") }
            .menuIndicator(.hidden)
            .modifier(Appears(when: editing))
        }
        .sharedBackgroundVisibility(.hidden)
        ToolbarItem(placement: .primaryAction) {
            Button { model.sheet = .save } label: { Text("Save") }
                .buttonStyle(PrimaryPill())
                .disabled(!model.canSave)
                .help("Review and save to the controller")
                .modifier(Appears(when: editing))
        }
        .sharedBackgroundVisibility(.hidden)
    }
}

/// Fades a control in and out while keeping its place. Out means unreachable too.
struct Appears: ViewModifier {
    let when: Bool
    func body(content: Content) -> some View {
        content.opacity(when ? 1 : 0).allowsHitTesting(when).accessibilityHidden(!when).disabled(!when)
    }
}

/// Paddle names beside the model, joined to each paddle by a thin line.
struct PaddleLabels: View {
    @Environment(\.colorScheme) private var scheme
    let model: AppModel
    let anchors: [String: CGPoint]
    private let size = CGSize(width: 112, height: 50)

    var body: some View {
        if let left = anchors["left"], let right = anchors["right"] {
            GeometryReader { g in
                // Seen from behind, the right hand is on the left.
                let x1 = max(size.width / 2, left.x - size.width / 2 - 4)
                let x2 = min(g.size.width - size.width / 2, right.x + size.width / 2 + 4)
                side("Right hand", [1, 2], x: x1, edge: size.width / 2)
                side("Left hand", [3, 4], x: x2, edge: -size.width / 2)
            }
            .accessibilityElement(children: .contain)
            .accessibilityLabel("Paddles")
        }
    }

    @ViewBuilder private func side(_ hand: String, _ pair: [Int], x: CGFloat, edge: CGFloat) -> some View {
        let points = pair.compactMap { anchors["P\($0)"] }
        if points.count == 2 {
            let middle = (points[0].y + points[1].y) / 2
            ForEach(0..<2, id: \.self) { i in
                let n = pair[i]
                let y = middle + (i == 0 ? -31 : 31)
                let on = model.paddle == n
                Path { $0.move(to: CGPoint(x: x + edge, y: y)); $0.addLine(to: points[i]) }
                    .stroke(Color(on ? scheme.palette.highlight : scheme.palette.leader), lineWidth: on ? 2 : 1)
                    .allowsHitTesting(false).accessibilityHidden(true)
                label(n, "\(hand), \(i == 0 ? "upper" : "lower") paddle").position(x: x, y: y)
            }
            Text(hand).font(.callout).foregroundStyle(Color(scheme.palette.muted))
                .position(x: x, y: middle - 31 - size.height / 2 - 14).accessibilityHidden(true)
        }
    }

    private func label(_ n: Int, _ place: String) -> some View {
        let target = model.current?.paddles[n - 1]
        let on = model.paddle == n
        let changed = model.paddleChanged(n)
        return Button { model.select(paddle: n) } label: {
            VStack(spacing: 1) {
                Text(changed ? "P\(n) •" : "P\(n)").font(.caption)
                Text(target?.shortName ?? "?").font(.title3.weight(.semibold)).lineLimit(1)
            }
            .frame(width: size.width, height: size.height)
        }
        .buttonStyle(KeyStyle(selected: on))
        .accessibilityLabel("P\(n), \(place)")
        .accessibilityValue("Acts as \(target?.name ?? "unknown")\(changed ? ", not saved" : "")")
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

struct PanelTitle: View {
    let text: String
    var body: some View { Text(text).font(.headline).accessibilityAddTraits(.isHeader) }
}

struct MappingPanel: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let model: AppModel
    private static let groups: [(String, [ButtonCode])] = [
        ("Buttons", [.a, .b, .x, .y]),
        ("D-pad", [.dpadUp, .dpadDown, .dpadLeft, .dpadRight]),
        ("Bumpers", [.lb, .rb]),
        ("Stick clicks", [.leftStick, .rightStick]),
        (" ", [.off]),
    ]

    var body: some View {
        VStack(spacing: 14) {
            title.font(.headline).accessibilityAddTraits(.isHeader)
            HStack(alignment: .top, spacing: 20) {
                ForEach(Self.groups, id: \.0) { title, buttons in
                    VStack(spacing: 6) {
                        HStack(spacing: 6) { ForEach(buttons, id: \.self, content: key) }
                        Text(title).font(.callout).foregroundStyle(Color(scheme.palette.muted)).accessibilityHidden(true)
                    }
                }
                VStack(spacing: 6) {
                    pressKey
                    Text("On controller").fixedSize().font(.callout).foregroundStyle(Color(scheme.palette.muted)).accessibilityHidden(true)
                }
            }
        }
        .disabled(model.isWriting || model.current == nil)
    }

    /// Says what the paddle does now, or what the app is waiting for.
    private var title: Text {
        if model.listening { return Text("Press a button on your controller for P\(model.paddle)") }
        return Text("P\(model.paddle) acts as ").fontWeight(.regular) + Text(model.current?.paddles[model.paddle - 1].name ?? "?")
    }

    /// One more way to choose, so it sits with the others: press the button on the real controller.
    private var pressKey: some View {
        Button { model.toggleListening() } label: {
            HStack(spacing: 5) {
                Image(systemName: model.listening ? "gamecontroller.fill" : "gamecontroller")
                    .foregroundStyle(Color(model.listening ? scheme.palette.accent : scheme.palette.text))
                    .symbolEffect(.pulse, options: .repeating, isActive: model.listening && !reduceMotion)
                Text(model.listening ? "Cancel" : "Press")
            }
            .font(.body).frame(width: 80, height: 40)
        }
        .buttonStyle(KeyStyle(selected: false))
        .overlay { if model.listening { RoundedRectangle(cornerRadius: 9).strokeBorder(Color(scheme.palette.accent), lineWidth: 2).allowsHitTesting(false) } }
        .keyboardShortcut(model.listening ? .cancelAction : nil)
        .disabled(!model.canListen)
        .help(model.listening ? "Stop waiting (Esc)" : "Set P\(model.paddle) by pressing a button on the controller")
        .accessibilityLabel(model.listening ? "Cancel" : "Set P\(model.paddle) by pressing a button on the controller")
    }

    private func key(_ b: ButtonCode) -> some View {
        let on = model.current?.paddles[model.paddle - 1] == b
        return Button { model.assign(b) } label: { face(b).font(.body).frame(width: 44, height: 40) }
            .buttonStyle(KeyStyle(selected: on))
            .help(b.name)
            .accessibilityLabel(b.name)
            .accessibilityAddTraits(on ? .isSelected : [])
    }

    @ViewBuilder private func face(_ b: ButtonCode) -> some View {
        switch b {
        case .dpadUp: Image(systemName: "arrow.up")
        case .dpadDown: Image(systemName: "arrow.down")
        case .dpadLeft: Image(systemName: "arrow.left")
        case .dpadRight: Image(systemName: "arrow.right")
        case .leftStick: Text("Left")
        case .rightStick: Text("Right")
        default: Text(b.name)
        }
    }
}

struct LightPanel: View {
    @Environment(\.colorScheme) private var scheme
    let model: AppModel
    @State private var hexText = ""
    @FocusState private var editingHex: Bool

    private static let swatches: [(String, ProfileColor)] = [
        ("White (default)", .standard),
        ("Red", .custom(RGB(0xFF, 0x20, 0x20))), ("Orange", .custom(RGB(0xFF, 0x7A, 0x00))),
        ("Yellow", .custom(RGB(0xFF, 0xD0, 0x00))), ("Green", .custom(RGB(0x20, 0xE0, 0x40))),
        ("Teal", .custom(RGB(0x00, 0xD8, 0xC0))), ("Blue", .custom(RGB(0x20, 0x60, 0xFF))),
        ("Purple", .custom(RGB(0x9A, 0x30, 0xFF))), ("Pink", .custom(RGB(0xFF, 0x40, 0xB0))),
    ]
    private var color: ProfileColor { model.current?.color ?? .standard }
    private var hexIsBad: Bool { !hexText.isEmpty && RGB(hex: hexText) == nil }
    private var name: String { Self.swatches.first { $0.1 == color }?.0 ?? color.name }

    var body: some View {
        VStack(spacing: 14) {
            PanelTitle(text: "Light: \(name), \(model.current?.brightness ?? 100)%")
            HStack(spacing: 22) {
                HStack(spacing: 6) { ForEach(Self.swatches, id: \.0) { swatch($0.0, $0.1) } }
                ColorPicker("Custom color", selection: picked, supportsOpacity: false).labelsHidden().help("Custom color")
                TextField("Hex color code", text: $hexText, prompt: Text("#RRGGBB"))
                    .labelsHidden().textFieldStyle(.roundedBorder).font(.body.monospaced()).frame(width: 92)
                    .focused($editingHex)
                    .accessibilityLabel("Hex color code")
                    .onSubmit(applyHex)
                    .onChange(of: editingHex) { _, now in if !now { applyHex() } }
                Slider(value: Binding { Double(model.current?.brightness ?? 100) } set: { model.setBrightness(Int($0.rounded())) }, in: 0...100) {
                    Text("Brightness")
                } minimumValueLabel: {
                    Image(systemName: "sun.min").accessibilityHidden(true)
                } maximumValueLabel: {
                    Image(systemName: "sun.max").accessibilityHidden(true)
                }
                .labelsHidden().frame(width: 170).help("Brightness")
                .accessibilityLabel("Brightness")
                .accessibilityValue("\(model.current?.brightness ?? 100) percent")
            }
            .frame(height: 40)
            if hexIsBad {
                Text("Use 6 digits, 0–9 and A–F.").font(.callout).foregroundStyle(Color(scheme.palette.warning))
            }
        }
        .disabled(model.isWriting || model.current == nil)
        .onChange(of: color, initial: true) { syncHex() }
        .onChange(of: model.profile) { syncHex() }
    }

    private func swatch(_ name: String, _ c: ProfileColor) -> some View {
        let on = color == c
        return Button { model.setColor(c) } label: {
            Circle().fill(Color(c.displayRGB))
                .overlay { Circle().strokeBorder(Color(scheme.palette.leader), lineWidth: 1) }
                .frame(width: 26, height: 26)
                .overlay {
                    if on {
                        Image(systemName: "checkmark").font(.caption.bold())
                            .foregroundStyle(c.displayRGB.luminance > 0.18 ? .black : .white)
                    }
                }
                .frame(width: 34, height: 40).contentShape(.rect)
        }
        .buttonStyle(.plain)
        .help(name)
        .accessibilityLabel(name)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private var picked: Binding<Color> {
        Binding { Color(color.displayRGB) } set: { new in
            guard let c = NSColor(new).usingColorSpace(.sRGB) else { return }
            func byte(_ v: CGFloat) -> UInt8 { UInt8((min(max(v, 0), 1) * 255).rounded()) }
            model.setColor(.custom(RGB(byte(c.redComponent), byte(c.greenComponent), byte(c.blueComponent))))
        }
    }

    private func syncHex() { if case .custom(let c) = color { hexText = c.hex } else { hexText = "" } }
    private func applyHex() { if let c = RGB(hex: hexText), color != .custom(c) { model.setColor(.custom(c)) } }
}

/// One quiet line for anything worth knowing right now. Empty most of the time.
struct StatusLine: View {
    @Environment(\.colorScheme) private var scheme
    let model: AppModel

    var body: some View {
        Group {
            if model.isWriting {
                HStack(spacing: 8) { ProgressView().controlSize(.small); Text("Saving. Keep the cable plugged in.") }
            } else if let problem {
                Label(problem, systemImage: "exclamationmark.triangle").foregroundStyle(Color(scheme.palette.warning))
            } else if model.phase == .ready, let n = model.notice {
                Text(n)
            } else if model.phase == .ready, model.controllerProfile == 0 {
                Text("The controller is on its default profile, which can't be edited. Press its Profile button to use 1, 2 or 3.")
            }
        }
        .font(.callout).foregroundStyle(Color(scheme.palette.muted))
        .lineLimit(2).multilineTextAlignment(.center)
    }

    private var problem: String? {
        guard model.phase == .ready else { return nil }
        if let r = model.readOnlyReason { return r }
        return model.current == nil ? "Profile \(model.profile) holds data this app doesn't recognize, so it can't be edited." : nil
    }
}

struct ConnectPanel: View {
    @Environment(\.colorScheme) private var scheme
    let model: AppModel

    var body: some View {
        VStack(spacing: 12) {
            VStack(spacing: 5) {
                Text(title).font(.title2.weight(.semibold)).accessibilityAddTraits(.isHeader)
                Text(message).foregroundStyle(Color(scheme.palette.muted)).multilineTextAlignment(.center)
                    .frame(maxWidth: 560).fixedSize(horizontal: false, vertical: true)
            }
            HStack(spacing: 10) {
                switch model.phase {
                case .needsHelper(let waiting):
                    Button(waiting ? "Open System Settings" : "Turn on helper") { model.turnOnHelper() }.buttonStyle(.borderedProminent)
                case .failed:
                    Button("Try again") { model.retry() }.buttonStyle(.borderedProminent)
                case .searching:
                    Button("Try a sample controller") { model.trySample() }
                case .connecting, .ready:
                    ProgressView().controlSize(.small)
                }
            }
            .controlSize(.large)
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
