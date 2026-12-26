import PaddleCore
import SwiftUI

@main
struct PaddleMapperApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate

    var body: some Scene {
        Window("X-Pad Mapper", id: "main") {
            MainView(model: delegate.model)
                .frame(minWidth: 860, minHeight: 600)
                .onAppear {
                    delegate.model.start()
                    delegate.setUpWindow()
                    #if DEBUG
                    DebugTour.runIfAsked(delegate.model)
                    #endif
                }
        }
        .defaultSize(width: 1080, height: 600)
        .windowToolbarStyle(.unified)
        .commands { AppCommands(model: delegate.model) }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let model = AppModel()

    private var mainWindow: NSWindow? { NSApp.windows.first { $0.identifier?.rawValue.contains("main") == true } }

    func setUpWindow() {
        guard let window = mainWindow else { return }
        // Without this, macOS mixes its own gray into the top bar in full screen.
        window.backgroundColor = NSColor(name: nil) { look in
            NSColor((look.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? Palette.dark : .light).window)
        }
        // Closing the window ends the app, so ask to quit while the window is still there. Then it can show the question,
        // and it stays if the answer is no or a save is running.
        let close = window.standardWindowButton(.closeButton)
        close?.target = NSApp
        close?.action = #selector(NSApplication.terminate(_:))
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        #if DEBUG
        print("quit requested by \(NSApp.currentEvent.map { "\($0.type.rawValue)" } ?? "no event"), window visible: \(NSApp.windows.contains { $0.isVisible })")
        #endif
        if model.isWriting { return .terminateCancel }
        if !model.changes.isEmpty, !model.isSample, !model.quitsAnyway {
            // Ask in the window. Without one, a plain alert has to do.
            if let w = mainWindow, w.isVisible {
                w.makeKeyAndOrderFront(nil)
                model.sheet = .quit
                return .terminateCancel
            }
            let a = NSAlert()
            a.messageText = "Quit without saving?"
            a.informativeText = "Your unsaved changes will be lost."
            a.addButton(withTitle: "Keep editing")
            a.addButton(withTitle: "Quit without saving")
            if a.runModal() == .alertFirstButtonReturn { return .terminateCancel }
        }
        // Hand the controller back to macOS before leaving.
        Task { await model.quit(); sender.reply(toApplicationShouldTerminate: true) }
        // A controller that stops answering must not keep the app open. Leaving also makes the helper let go.
        Task { try? await Task.sleep(for: .seconds(4)); sender.reply(toApplicationShouldTerminate: true) }
        return .terminateLater
    }
}

struct AppCommands: Commands {
    let model: AppModel

    var body: some Commands {
        CommandGroup(replacing: .appInfo) { Button("About X-Pad Mapper") { About.show() } }
        CommandGroup(replacing: .newItem) {}
        CommandGroup(replacing: .saveItem) {
            Button("Save to controller…") { model.sheet = .save }.keyboardShortcut("s").disabled(!model.canSave)
            Button("Revert changes") { model.revert() }.keyboardShortcut("r", modifiers: [.command, .shift]).disabled(model.changes.isEmpty || model.isWriting)
            Divider()
            Button("Read settings again") { model.reload() }.keyboardShortcut("r").disabled(model.phase != .ready || model.isWriting)
            Button("Restore backup…") { model.sheet = .restore }.disabled(!model.canRestore)
            Button("Show backups in Finder") { model.showBackups() }.disabled(model.info == nil || model.isSample)
            Divider()
            Button("Remove helper") { model.removeHelper() }.disabled(model.isWriting)
        }
        CommandGroup(before: .toolbar) {
            Button("Show front (light)") { model.face = .front }.keyboardShortcut("[").disabled(model.phase != .ready)
            Button("Show back (paddles)") { model.face = .back }.keyboardShortcut("]").disabled(model.phase != .ready)
            Divider()
        }
        CommandMenu("Controller") {
            ForEach(1...3, id: \.self) { p in
                Button("Show profile \(p)") { model.select(profile: p) }.keyboardShortcut(KeyEquivalent(Character("\(p)")))
            }
            Divider()
            ForEach(1...4, id: \.self) { n in
                Button("Select paddle P\(n)") { model.select(paddle: n) }.keyboardShortcut(KeyEquivalent(Character("\(n)")), modifiers: [.command, .option])
            }
            Divider()
            Button(model.listening ? "Stop waiting for a button" : "Set P\(model.paddle) by pressing a button") { model.toggleListening() }
                .keyboardShortcut("l").disabled(!model.canListen)
            Menu("P\(model.paddle) acts as") {
                ForEach(ButtonCode.allCases, id: \.self) { b in Button(b.name) { model.assign(b) } }
            }
        }
    }
}

/// The About window: who made what, all visible at once. The 3D model's license requires its credit here.
@MainActor
enum About {
    private static var window: NSWindow?

    static func show() {
        let w = window ?? make()
        if !w.isVisible { w.center() }
        window = w
        w.makeKeyAndOrderFront(nil)
        NSApp.activate()
    }

    /// Everything the window says, in order.
    static let sections: [(String, [String])] = [
        ("Unofficial app", [Disclaimer.text, Disclaimer.risk]),
        ("3D model", [ModelCredit.text, ModelCredit.changes]),
        ("Xbox logo", [ModelCredit.logo]),
    ]

    private static func make() -> NSWindow {
        let content = NSHostingView(rootView: AboutView())
        content.safeAreaRegions = []
        let w = NSWindow(contentRect: .zero, styleMask: [.titled, .closable, .fullSizeContentView], backing: .buffered, defer: false)
        w.title = "About X-Pad Mapper"
        w.titleVisibility = .hidden
        w.titlebarAppearsTransparent = true
        w.isReleasedWhenClosed = false
        w.contentView = content
        w.setContentSize(content.fittingSize)
        return w
    }
}

struct AboutView: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let p = scheme.palette
        VStack(spacing: 0) {
            Image(nsImage: NSImage(named: "AppIcon") ?? NSApp.applicationIconImage).resizable().frame(width: 72, height: 72).accessibilityHidden(true)
            Text("X-Pad Mapper").font(.heading).padding(.top, 8).accessibilityAddTraits(.isHeader)
            Text("Version \(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?")").font(.normal).foregroundStyle(Color(p.muted))
            VStack(alignment: .leading, spacing: 14) {
                ForEach(About.sections, id: \.0) { title, lines in
                    VStack(alignment: .leading, spacing: 6) {
                        Rectangle().fill(Color(p.hair)).frame(height: 1).padding(.bottom, 4)
                        Text(title).font(.small).foregroundStyle(Color(p.muted)).accessibilityAddTraits(.isHeader)
                        ForEach(lines, id: \.self) { Text(Self.linked($0)).font(.small).lineSpacing(1).fixedSize(horizontal: false, vertical: true) }
                    }
                }
            }
            .frame(width: 400).padding(.top, 20)
            .textSelection(.enabled)
        }
        .padding(.top, 36).padding(.bottom, 28).padding(.horizontal, 32)
        .foregroundStyle(Color(p.text)).tint(Color(p.text))
        .background(Color(p.window))
    }

    private static func linked(_ line: String) -> AttributedString {
        var out = AttributedString(line)
        for link in [ModelCredit.source, ModelCredit.licenseURL] {
            if let r = out.range(of: link) { out[r].link = URL(string: link); out[r].underlineStyle = .single }
        }
        return out
    }
}
