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
                    #if DEBUG
                    DebugTour.runIfAsked(delegate.model)
                    #endif
                }
        }
        .defaultSize(width: 1000, height: 700)
        .windowToolbarStyle(.unified)
        .commands { AppCommands(model: delegate.model) }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let model = AppModel()

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        #if DEBUG
        print("quit requested by \(NSApp.currentEvent.map { "\($0.type.rawValue)" } ?? "no event"), window visible: \(NSApp.windows.contains { $0.isVisible })")
        #endif
        if model.isWriting { return .terminateCancel }
        if !model.changes.isEmpty, !model.isSample {
            let a = NSAlert()
            a.messageText = "Quit without saving?"
            a.informativeText = "Your unsaved changes will be lost."
            a.addButton(withTitle: "Keep editing")
            a.addButton(withTitle: "Quit without saving")
            if a.runModal() == .alertFirstButtonReturn { return .terminateCancel }
        }
        // Hand the controller back to macOS before leaving.
        Task { await model.quit(); sender.reply(toApplicationShouldTerminate: true) }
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

    private static func make() -> NSWindow {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?"
        let icon = NSImageView(image: NSImage(named: "AppIcon") ?? NSApp.applicationIconImage)
        icon.setAccessibilityElement(false)
        icon.widthAnchor.constraint(equalToConstant: 72).isActive = true
        icon.heightAnchor.constraint(equalToConstant: 72).isActive = true
        let name = NSTextField(labelWithString: "X-Pad Mapper")
        name.font = .systemFont(ofSize: 17, weight: .semibold)
        let number = NSTextField(labelWithString: "Version \(version)")
        number.textColor = .secondaryLabelColor

        let width: CGFloat = 400
        let text = NSTextView(frame: NSRect(x: 0, y: 0, width: width, height: 10))
        text.isEditable = false
        text.drawsBackground = false
        text.textContainerInset = .zero
        text.textStorage?.setAttributedString(credits())
        text.setAccessibilityLabel("Disclaimer and credits")
        text.layoutManager!.ensureLayout(for: text.textContainer!)
        text.widthAnchor.constraint(equalToConstant: width).isActive = true
        text.heightAnchor.constraint(equalToConstant: ceil(text.layoutManager!.usedRect(for: text.textContainer!).height)).isActive = true

        let stack = NSStackView(views: [icon, name, number, text])
        stack.orientation = .vertical
        stack.spacing = 4
        stack.setCustomSpacing(8, after: icon)
        stack.setCustomSpacing(18, after: number)
        stack.translatesAutoresizingMaskIntoConstraints = false
        let content = NSView()
        content.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: content.topAnchor, constant: 16), stack.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -24),
            stack.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 28), stack.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -28)])
        let w = NSWindow(contentRect: .zero, styleMask: [.titled, .closable], backing: .buffered, defer: false)
        w.title = "About X-Pad Mapper"
        w.isReleasedWhenClosed = false
        w.contentView = content
        w.setContentSize(content.fittingSize)
        return w
    }

    private static func credits() -> NSAttributedString {
        let out = NSMutableAttributedString()
        func add(_ line: String, heading: Bool = false) {
            let style = NSMutableParagraphStyle()
            style.paragraphSpacing = heading ? 2 : 7
            if heading, out.length > 0 { style.paragraphSpacingBefore = 7 }
            out.append(NSAttributedString(string: (out.length > 0 ? "\n" : "") + line, attributes: [
                .font: NSFont.systemFont(ofSize: 12, weight: heading ? .semibold : .regular), .foregroundColor: NSColor.labelColor, .paragraphStyle: style]))
        }
        add("Unofficial app", heading: true); add(Disclaimer.text); add(Disclaimer.risk)
        add("3D model", heading: true); add(ModelCredit.text); add(ModelCredit.changes)
        add("X-Pad logo", heading: true); add(ModelCredit.logo)
        for link in [ModelCredit.source, ModelCredit.licenseURL] {
            out.addAttribute(.link, value: URL(string: link)!, range: (out.string as NSString).range(of: link))
        }
        return out
    }
}
