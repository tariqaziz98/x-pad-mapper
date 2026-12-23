#if DEBUG
import AppKit
import PaddleCore

/// Debug builds only: `--tour <folder>` drives the app on the sample controller, checks each step and saves pictures.
@MainActor
enum DebugTour {
    /// Captures this app's own window, 3D content included. The function left the SDK but not the system.
    private static func capture(_ id: CGWindowID) -> CGImage? {
        typealias Fn = @convention(c) (CGRect, UInt32, CGWindowID, UInt32) -> Unmanaged<CGImage>?
        guard let f = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "CGWindowListCreateImage") else { return nil }
        return unsafeBitCast(f, to: Fn.self)(.null, 1 << 3, id, 1)?.takeRetainedValue()
    }

    /// `--pictures <folder>`: the controller on a transparent background, for the website.
    private static func pictures(_ model: AppModel, to folder: URL) async {
        func wait(_ s: Double) async { try? await Task.sleep(for: .seconds(s)) }
        func find(_ v: NSView) -> StageView? { (v as? StageView) ?? v.subviews.lazy.compactMap(find).first }
        await wait(1)
        let window = NSApp.windows.first { $0.frame.width > 700 }!
        window.setContentSize(NSSize(width: 1500, height: 880))
        model.trySample(); await wait(3.5)
        let stage = find(window.contentView!)!
        func save(_ name: String) async {
            await wait(1.2)
            guard let t = stage.snapshot().tiffRepresentation, let png = NSBitmapImageRep(data: t)?.representation(using: .png, properties: [:]) else { return print("FAIL \(name)") }
            try? png.write(to: folder.appending(path: "\(name).png")); print("ok   \(name)")
        }
        for (theme, look) in [("light", NSAppearance.Name.aqua), ("dark", .darkAqua)] {
            NSApp.appearance = NSAppearance(named: look)
            model.face = .back
            for n in 1...4 { model.select(paddle: n); await save("back-p\(n)-\(theme)") }
            model.face = .front; await save("front-\(theme)")
        }
        model.face = .back; await wait(1)
        for n in 1...4 {
            let q = stage.convert(stage.windowPoint(of: "P\(n)")!, from: nil)
            print("ok   anchor P\(n) \(q.x / stage.bounds.width) \(1 - q.y / stage.bounds.height)")
        }
        exit(0)
    }

    static func runIfAsked(_ model: AppModel) {
        if let i = CommandLine.arguments.firstIndex(of: "--pictures"), CommandLine.arguments.count > i + 1 {
            let folder = URL(filePath: CommandLine.arguments[i + 1])
            Task { await pictures(model, to: folder) }
            return
        }
        guard let i = CommandLine.arguments.firstIndex(of: "--tour"), CommandLine.arguments.count > i + 1 else { return }
        let folder = URL(filePath: CommandLine.arguments[i + 1])
        Task {
            func check(_ ok: Bool, _ what: String) { print(ok ? "ok   \(what)" : "FAIL \(what)") }
            func wait(_ s: Double = 0.5) async { try? await Task.sleep(for: .seconds(s)) }
            @MainActor func shot(_ name: String, after: Double = 0.5) async {
                await wait(after)
                for (n, w) in NSApp.windows.filter({ $0.isVisible && $0.frame.width > 250 }).enumerated() {
                    guard let image = capture(CGWindowID(w.windowNumber)) else { print("FAIL capture \(name)"); continue }
                    try? NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])?.write(to: folder.appending(path: "\(name)-\(n).png"))
                }
            }
            await wait(1)
            NSApp.appearance = NSAppearance(named: .aqua)
            // The tightest fit, whatever size the last run left behind.
            NSApp.windows.first { $0.frame.width > 700 }?.setContentSize(NSSize(width: 860, height: 600)); await wait(0.3)
            await shot("1-connect")
            let stageHeight = NSApp.windows.first { $0.frame.width > 700 }!.contentLayoutRect.height
            model.trySample(); await wait(0.12)
            check(model.phase == .ready && !model.isRevealed, "only the controller shows while it starts to spin")
            await wait(0.12)
            check(model.sampleTransport?.previewedLight == AppModel.greetingGreen, "light turns green on connect")
            for i in 0..<20 { await shot(String(format: "f%02d", i), after: 0.05) }
            check(NSApp.windows.first { $0.frame.width > 700 }!.contentLayoutRect.height == stageHeight, "nothing shifts when the controls arrive")
            await wait(0.8)
            check(model.sampleTransport?.previewedLight == nil, "light returns to the stored color")
            check(model.phase == .ready, "sample connects")
            let original = model.saved
            check(model.face == .back, "opens on the paddles")
            await wait(0.4); await shot("2-back")
            let sim = model.sampleTransport!
            sim.setPaddles(0b0100); await wait(0.2)
            check(model.paddle == 3, "pressing P3 selects it")
            model.face = .front; await wait(0.1); sim.setPaddles(0); sim.setPaddles(0b0100); await wait(0.2)
            check(model.face == .back, "pressing a paddle turns to the back")
            model.assign(.dpadLeft)
            model.setColor(.custom(RGB(0x20, 0x60, 0xFF))); await wait(0.2)
            check(sim.previewedLight == RGB(0x20, 0x60, 0xFF), "real light previews the color")
            model.setBrightness(45); await wait(0.2)
            check(sim.previewedLight == RGB(0x20, 0x60, 0xFF).dimmed(to: 45), "real light previews the brightness")
            sim.pressProfileButton(to: 2); await wait(0.2)
            check(model.profile == 2 && model.changes.count == 3, "Profile button switches view and keeps unsaved changes")
            check(sim.previewedLight == nil, "preview ends on the other profile")
            model.assign(.off)
            sim.pressProfileButton(to: 0); await wait(0.2)
            check(model.profile == 2 && model.controllerProfile == 0, "default profile isn't edited")
            sim.pressProfileButton(to: 1); await wait(0.2)
            await wait(0.6)
            let window = NSApp.windows.first { $0.frame.width > 700 }!
            func find(_ v: NSView) -> StageView? { v as? StageView ?? v.subviews.lazy.compactMap(find).first }
            let stage = find(window.contentView!)!
            func mouse(_ t: NSEvent.EventType, _ p: CGPoint) {
                let e = NSEvent.mouseEvent(with: t, location: p, modifierFlags: [], timestamp: 0, windowNumber: window.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1)!
                switch t { case .leftMouseDown: stage.mouseDown(with: e); case .leftMouseDragged: stage.mouseDragged(with: e); default: stage.mouseUp(with: e) }
            }
            let half = StageView.welcomeLength / 2
            check(stage.halfAfter.map { abs($0 - half) < 0.1 } ?? false, "interface fades in halfway (\(stage.halfAfter.map { String(format: "%.2f", $0) } ?? "never") of \(StageView.welcomeLength) s)")
            for n in [1, 2, 4, 3] {
                let p = stage.windowPoint(of: "P\(n)")!
                mouse(.leftMouseDown, p); mouse(.leftMouseUp, p)
                check(model.paddle == n, "clicking P\(n) on the model selects it (at \(Int(p.x)),\(Int(p.y)), window \(Int(window.frame.width))x\(Int(window.frame.height)), got P\(model.paddle))")
            }
            let mid = CGPoint(x: 400, y: 400)
            for (dx, face) in [(260.0, AppModel.Face.front), (40, .front), (-300, .back)] {
                mouse(.leftMouseDown, mid); mouse(.leftMouseDragged, CGPoint(x: mid.x + dx, y: mid.y)); mouse(.leftMouseUp, CGPoint(x: mid.x + dx, y: mid.y))
                await wait(0.7)
                check(model.face == face, "dragging \(Int(dx)) points settles on the \(face)")
            }
            sim.setPaddles(0)      // an earlier step left one pressed
            model.face = .back; await wait(0.7)
            let rows: [(String, Control, String, UInt8, UInt8, UInt16)] = [
                ("A", .a, "faceA", 0x10, 0, 0), ("Y", .y, "faceY", 0x80, 0, 0), ("Menu", .menu, "menuButton", 0x04, 0, 0),
                ("D-pad left", .dpadLeft, "dpad", 0, 0x04, 0), ("LB", .lb, "LB", 0, 0x10, 0), ("left trigger", .lt, "LT", 0, 0, 900),
                ("right stick", .rightStick, "stickR", 0, 0x80, 0),
            ]
            for (title, control, part, b0, b1, lt) in rows {
                sim.setButtons(b0, b1, leftTrigger: lt); await wait(0.15)
                let down = model.held == [control] && stage.lit.contains(part) && stage.isStill
                if control == .a { check(model.face == .front, "pressing a front button turns to the front"); await wait(0.6) }
                await shot("p-\(part)", after: control == .lt ? 0.7 : 0.05)
                sim.setButtons(0, 0); await wait(0.15)
                check(down && model.held.isEmpty && stage.lit.isEmpty && stage.isStill, "\(title) lights up without moving, then goes out")
                if control == .lt { check(model.face == .back, "pulling a trigger turns to the back") }
            }
            model.face = .front; await wait(0.7); await shot("g-blue", after: 0.05)
            for p in [2, 3, 1] {
                model.select(profile: p); await wait(0.15)
                check(stage.lights == p, "profile \(p) tab lights \(p) of 3 dashes"); await shot("d-\(p)", after: 0.25)
            }
            model.face = .back; await wait(0.7)
            sim.setSticks(0.2, 0, 0, 0); await wait(0.15)
            check(model.face == .back && stage.leaning["stickL"] != nil, "a small stick movement doesn't turn the model"); sim.setSticks(0, 0, 0, 0); await wait(0.1)
            for (name, v) in [("up", (0.0, 1.0)), ("right", (1, 0)), ("down", (0, -1)), ("left", (-1, 0)), ("diagonal", (0.7, 0.7))] {
                sim.setSticks(v.0, v.1, v.0, v.1); await wait(name == "up" ? 0.8 : 0.2)
                check(model.face == .front && stage.leaning.count == 2 && stage.lit == ["stickL", "stickR"] && stage.isStill, "sticks lean \(name)")
                await shot("s-\(name)", after: 0.1)
            }
            sim.setSticks(1, 0, 0, 0); sim.setButtons(0, 0xC0); await wait(0.3); await shot("s-clicks", after: 0.1)
            check(model.held == [.leftStick, .rightStick] && stage.leaning.keys.sorted() == ["stickL"], "left pushed and clicked, right only clicked")
            sim.setButtons(0, 0); sim.setSticks(0, 0, 0, 0); await wait(0.3)
            check(stage.leaning.isEmpty && stage.lit.isEmpty, "sticks return to the middle")
            sim.setGuide(true); await wait(0.15)
            check(model.held == [.guide] && stage.lit == ["guide"], "Xbox button lights up"); await shot("g-down", after: 0.1); sim.setGuide(false); await wait(0.3)
            sim.setButtons(0x90, 0x59, leftTrigger: 900); await shot("p-many", after: 0.3); sim.setButtons(0, 0)
            sim.setPaddles(0b0010); await wait(0.15)
            check(model.held == [.p2] && model.face == .back, "a paddle shows as itself, not as the button it is mapped to")
            await wait(0.6); await shot("p-P2", after: 0.05); sim.setPaddles(0); await wait(0.2)
            model.select(paddle: 3)
            // Names of the system controls. SwiftUI's own buttons don't appear in an in-process walk.
            (NSApp as NSObject).perform(NSSelectorFromString("accessibilitySetValue:forAttribute:"), with: true as NSNumber, with: "AXEnhancedUserInterface")
            await wait(0.5)
            var nameless = 0, named: [String] = []
            func walk(_ e: Any, _ depth: Int) {
                guard depth < 40, let a = e as? NSAccessibilityProtocol else { return }
                let role = a.accessibilityRole()
                if [.button, .radioButton, .textField, .colorWell, .menuButton].contains(role) {
                    let label = [a.accessibilityLabel(), a.accessibilityTitle()].compactMap { $0 }.first { !$0.isEmpty }
                    if let label { named.append(label + ((a.accessibilityValue() as? String).map { " = \($0)" } ?? "")) } else if ![NSAccessibility.Subrole.closeButton, .minimizeButton, .zoomButton, .fullScreenButton].contains(a.accessibilitySubrole()) { nameless += 1; print("FAIL nameless \(role?.rawValue ?? "?") \(type(of: e)) frame \(a.accessibilityFrame()) help \(a.accessibilityHelp() ?? "-")") }
                }
                a.accessibilityChildren()?.forEach { walk($0, depth + 1) }
            }
            for f in [AppModel.Face.front, .back] { model.face = f; await wait(0.7); walk(window, 0) }
            print("ok   VoiceOver names: \(NSOrderedSet(array: named).array.map { "\($0)" }.joined(separator: " | "))")
            check(nameless == 0, "every system control has a spoken name; SwiftUI buttons need a manual VoiceOver pass")
            await shot("3-edited")
            model.face = .front; await shot("3b-turning", after: 0.09); await wait(0.6); await shot("3c-front")
            NSApp.appearance = NSAppearance(named: .darkAqua); await shot("4-dark-front"); model.face = .back; await wait(0.8); await shot("4-dark-back"); NSApp.appearance = NSAppearance(named: .aqua)
            model.sheet = .save; await shot("5-review")
            check(NSApp.windows.contains { $0.attachedSheet != nil }, "the save review is a modal window")
            model.sheet = nil; await wait()
            check(sim.storedPages == original.pages, "nothing stored before Save")
            model.save(); await wait(1)
            check(model.changes.isEmpty && model.toast?.kind == .success, "save finishes with a green toast"); await shot("t-saved", after: 0.2)
            check(Snapshot(pages: sim.storedPages).settings(1)?.paddles[2] == .dpadLeft, "profile 1 stored")
            check(Snapshot(pages: sim.storedPages).settings(1)?.brightness == 45, "brightness stored")
            check(Snapshot(pages: sim.storedPages).settings(2)?.paddles[2] == .off, "profile 2 stored")
            model.sheet = .restore; await shot("6-restore"); model.sheet = nil; await wait()
            model.restore(); await wait(1)
            check(sim.storedPages == original.pages, "restore is byte-exact")
            let codes: [[ButtonCode]] = [[.dpadUp, .lb, .leftStick, .off], [.dpadRight, .rb, .rightStick, .dpadDown], [.a, .x, .y, .lb]]
            for p in 1...3 {
                model.select(profile: p)
                for n in 1...4 { model.select(paddle: n); model.assign(codes[p - 1][n - 1]) }
                model.setBrightness(20 * p)
            }
            model.sheet = .save; await shot("9-many"); model.sheet = nil; await wait()
            NSApp.appearance = NSAppearance(named: .darkAqua); model.sheet = .save; await shot("9-many-dark"); model.sheet = nil; await wait(); NSApp.appearance = NSAppearance(named: .aqua)
            model.revert(); model.select(profile: 1)
            model.select(paddle: 1); await wait(0.7)
            sim.setButtons(0x20, 0); await wait(0.1); sim.setButtons(0, 0); await wait(0.1)
            check(model.changes.isEmpty, "pressing buttons changes nothing unless listening")
            model.select(paddle: 1); await wait(0.7); model.toggleListening(); await shot("t-listening", after: 0.3)
            sim.setButtons(0, 0, leftTrigger: 900); await wait(0.15); sim.setButtons(0, 0)
            check(model.listening && model.toast?.kind == .error && model.changes.isEmpty, "a trigger gives a red toast and keeps listening"); await shot("t-wrong", after: 0.3)
            NSApp.appearance = NSAppearance(named: .darkAqua); await shot("t-wrong-dark", after: 0.3); NSApp.appearance = NSAppearance(named: .aqua)
            sim.setButtons(0x04, 0); await wait(0.1); sim.setButtons(0, 0); sim.setGuide(true); sim.setGuide(false); sim.setSticks(1, 0, 0, 0); await wait(0.1); sim.setSticks(0, 0, 0, 0); await wait(0.1)
            check(model.listening && model.changes.isEmpty && model.face == .back, "Menu, Xbox and stick pushes are refused too")
            sim.setPaddles(0b0010); await wait(0.1); sim.setPaddles(0); await wait(0.1)
            check(model.listening && model.paddle == 2 && model.changes.isEmpty, "a paddle press switches paddle and keeps listening")
            sim.setButtons(0, 0x08); await wait(0.15); sim.setButtons(0, 0)
            check(!model.listening && model.current?.paddles[1] == .dpadRight && model.changes.count == 1 && model.toast?.kind == .success && model.face == .back, "D-pad right sets P2 and stops listening"); await shot("t-set", after: 0.3)
            NSApp.appearance = NSAppearance(named: .darkAqua); await shot("t-set-dark", after: 0.3); NSApp.appearance = NSAppearance(named: .aqua)
            check(sim.storedPages == original.pages, "setting by press stores nothing before Save")
            model.toggleListening(); model.toggleListening(); check(!model.listening, "listening can be canceled")
            model.patience = 0.5; model.toggleListening(); await wait(0.8); check(!model.listening && model.changes.count == 1, "listening stops by itself"); model.patience = 10
            sim.faults.dropWrites = (page: 0x20, times: 1); model.save(); await wait(1.2)
            check(model.toast?.kind == .error && model.toast?.stays == true, "a failed save gives a red toast that stays"); await shot("t-failed", after: 0.2)
            model.dismissToast(); model.revert(); await wait(0.2)
            About.show(); await wait(0.5)
            func text(_ v: NSView) -> String { ((v as? NSTextView)?.string ?? "") + v.subviews.map(text).joined() }
            let about = NSApp.windows.first { $0.isVisible && $0.contentView.map(text)?.contains(ModelCredit.text) == true }
            let shown = about?.contentView.map(text) ?? ""
            check(shown.contains(Disclaimer.text) && shown.contains(Disclaimer.risk) && shown.contains(ModelCredit.logo), "it shows the disclaimer and whose logo it is")
            func views(_ v: NSView) -> [NSView] { [v] + v.subviews.flatMap(views) }
            let body = about?.contentView.map(views)?.compactMap { $0 as? NSTextView }.first
            check(body.map { $0.enclosingScrollView == nil && $0.layoutManager!.usedRect(for: $0.textContainer!).height <= $0.frame.height + 1 } == true, "all of it is visible without scrolling")
            check(about != nil, "the About window credits the model")
            NSApp.appearance = NSAppearance(named: .darkAqua); await shot("a-dark", after: 0.3); NSApp.appearance = NSAppearance(named: .aqua); await shot("a-about", after: 0.3); about?.close(); await wait(0.2)
            let w = NSApp.windows.first { $0.frame.width > 700 }!, usual = w.contentLayoutRect.size
            for (name, size) in [("large", NSSize(width: 1500, height: 880)), ("smallest", NSSize(width: 860, height: 600))] {
                w.setContentSize(size); await wait(0.5); await shot("z-\(name)", after: 0.2)
                print("ok   size \(name): controller is \(Int(stage.shareOfWindow * 100))% of the window height")
                check(stage.shareOfWindow <= 0.56, "controller stays within its limit at \(Int(w.frame.width)) x \(Int(w.frame.height))")
            }
            check(StageView.pointsPerUnit(in: CGSize(width: 3800, height: 1900), window: 2160) * StageView.modelHeight / 2160 <= 0.551, "and on a 4K display")
            w.setContentSize(NSSize(width: 1100, height: 760)); await wait(0.4)
            func tap(_ a: UInt8, _ b: UInt8, _ t: UInt16 = 0) async { sim.setButtons(a, b, leftTrigger: 0, rightTrigger: t); await wait(0.05); sim.setButtons(0, 0); await wait(0.04) }
            await tap(0, 0x20); await tap(0, 0, 900); await tap(0, 0x10); await tap(0x10, 0)
            for b in [4, 2, 8, 1, 4, 2, 8] as [UInt8] { await tap(0, b) }
            check(model.party == nil, "no confetti one press early"); await tap(0, 1)
            check(model.party != nil && model.changes.isEmpty, "the combo throws confetti and changes nothing")
            await shot("c-1", after: 0.35); await shot("c-2", after: 0.8); await shot("c-3", after: 1.6)
            NSApp.appearance = NSAppearance(named: .darkAqua); await shot("c-4", after: 2.0); NSApp.appearance = NSAppearance(named: .aqua)
            for _ in 0..<40 where model.party != nil { await wait(0.25) }
            check(model.party == nil, "confetti is cleared away"); w.setContentSize(usual); await wait(0.3)
            model.assign(.lb); sim.unplug(); await wait(0.3)
            check(model.phase != .ready && !model.changes.isEmpty, "unplugging keeps unsaved changes")
            await shot("7-unplugged")
            NSApp.windows.first { $0.frame.width > 700 }?.setContentSize(NSSize(width: 860, height: 600))
            model.trySample(); await wait(2); model.face = .front; await wait(0.7); await shot("8-smallest")
            exit(0)
        }
    }
}
#endif
