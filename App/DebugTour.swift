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

    private static func find(_ v: NSView) -> StageView? { (v as? StageView) ?? v.subviews.lazy.compactMap(find).first }

    /// `--pictures <folder>`: the app in light and dark, for the website and the manual.
    private static func pictures(_ model: AppModel, to folder: URL) async {
        func wait(_ s: Double) async { try? await Task.sleep(for: .seconds(s)) }
        await wait(1)
        let window = NSApp.windows.first { $0.frame.width > 700 }!
        if window.styleMask.contains(.fullScreen) { window.toggleFullScreen(nil); await wait(2) }
        window.setContentSize(NSSize(width: 1080, height: 600))
        window.ignoresMouseEvents = true   // so a resting mouse lights nothing up
        func save(_ name: String, sheet: Bool = false) async {
            for (theme, look) in [("light", NSAppearance.Name.aqua), ("dark", .darkAqua)] {
                NSApp.appearance = NSAppearance(named: look); await wait(0.5)
                guard let w = sheet ? window.attachedSheet : window, let image = capture(CGWindowID(w.windowNumber)) else { print("FAIL \(name)"); continue }
                try? NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])?.write(to: folder.appending(path: "\(name)-\(theme).png")); print("ok   \(name)-\(theme)")
            }
        }
        await save("connect")
        model.trySample(); await wait(3)
        let sim = model.sampleTransport!
        model.select(paddle: 1); await wait(0.5); await save("app")
        model.toggleListening(); await wait(0.4); await save("listening")
        sim.setButtons(0, 0, leftTrigger: 900); await wait(0.15); sim.setButtons(0, 0); await wait(0.4); await save("wrong-button")
        model.toggleListening(); model.dismissToast()
        model.select(paddle: 3); model.assign(.dpadLeft)
        model.setColor(.custom(RGB(0x20, 0x60, 0xFF))); model.setBrightness(45)
        model.face = .front; await wait(0.9); await save("light")
        model.sheet = .save; await wait(0.6); await save("save", sheet: true); model.sheet = nil; await wait(0.6)
        model.save(); await wait(1.5); model.dismissToast()
        model.sheet = .restore; await wait(0.6); await save("restore", sheet: true)
        exit(0)
    }

    /// `--clicks <folder>`: real mouse clicks and drags on the sample controller.
    private static func clicks(_ model: AppModel, to folder: URL) async {
        func check(_ ok: Bool, _ what: String) { print(ok ? "ok   \(what)" : "FAIL \(what)") }
        func wait(_ s: Double) async { try? await Task.sleep(for: .seconds(s)) }
        await wait(1)
        let window = NSApp.windows.first { $0.frame.width > 700 }!
        if window.styleMask.contains(.fullScreen) { window.toggleFullScreen(nil); await wait(2) }
        window.setContentSize(NSSize(width: 1080, height: 600))
        model.trySample(); await wait(2.5); model.face = .front; await wait(0.8)
        func picture(_ name: String) {
            guard let image = capture(CGWindowID(window.windowNumber)) else { return }
            try? NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])?.write(to: folder.appending(path: "\(name)-0.png"))
        }
        // Real clicks, at the places the design puts things in a window of 1080 by 652.
        @MainActor func click(_ x: CGFloat, _ y: CGFloat, drag: CGFloat = 0) async {
            @MainActor func send(_ t: NSEvent.EventType, _ x: CGFloat) {
                NSApp.sendEvent(NSEvent.mouseEvent(with: t, location: CGPoint(x: x, y: 652 - y), modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1)!)
            }
            send(.leftMouseDown, x); await wait(0.05)
            if drag != 0 { for i in 1...5 { send(.leftMouseDragged, x + drag * CGFloat(i) / 5); await wait(0.03) } }
            send(.leftMouseUp, x + drag); await wait(0.25)
        }
        let wasColor = model.current!.color, wasBright = model.current!.brightness
        await click(739, 585); await wait(0.3); picture("h-colors")
        await click(799, 338); check(model.current?.color == .custom(RGB(0xFF, 0x20, 0x20)), "More colors opens, and Red is chosen with a click")
        await click(48, 587, drag: 243.5); check((model.current?.color.displayRGB.hue).map { abs($0 - 0.5) < 0.02 } == true, "dragging along the color bar picks teal in the middle (\(model.current!.color.name))")
        await click(950, 587); check(model.current!.brightness > 55 && model.current!.brightness < 65, "clicking the brightness line sets it (\(model.current!.brightness)%)")
        model.setColor(wasColor); model.setBrightness(wasBright)
        await click(571, 418); check(model.face == .back, "the Back card turns to the paddles"); await wait(0.6)
        await click(950, 262); check(model.paddle == 3, "clicking the P3 label selects it")
        await click(509, 418); check(model.face == .front, "the Front card turns to the light"); await wait(0.6)
        ChoiceStyle.showsAll = true
        for (name, size) in [("usual", NSSize(width: 1080, height: 600)), ("small", NSSize(width: 860, height: 600))] {
            window.setContentSize(size)
            for look in [NSAppearance.Name.aqua, .darkAqua] {
                NSApp.appearance = NSAppearance(named: look)
                for side in [AppModel.Face.back, .front] { model.face = side; await wait(1); picture("hover-\(name)-\(look == .aqua ? "light" : "dark")-\(side)") }
            }
        }
        exit(0)
    }

    /// `--quit <way>`: leaves in different ways. `check.sh` makes sure the app then ends by itself.
    private static func quit(_ model: AppModel, by way: String) async {
        func check(_ ok: Bool, _ what: String) { print(ok ? "ok   quit \(way): \(what)" : "FAIL quit \(way): \(what)") }
        func wait(_ s: Double) async { try? await Task.sleep(for: .seconds(s)) }
        await wait(0.5)
        let window = NSApp.windows.first { $0.frame.width > 700 }!
        @MainActor func click(_ p: CGPoint, in w: NSWindow) {
            for t in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
                NSApp.postEvent(NSEvent.mouseEvent(with: t, location: p, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: w.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1)!, atStart: false)
            }
        }
        // As a real click or key press arrives, not from this task.
        @MainActor func leave() {
            // The button itself, because a made-up mouse click on it can get lost while the Mac is busy.
            if way == "close" { window.standardWindowButton(.closeButton)!.perform(#selector(NSButton.performClick(_:)), with: nil, afterDelay: 0) }
            else { NSApp.perform(#selector(NSApplication.terminate(_:)), with: nil, afterDelay: 0) }
        }
        model.trySample(); await wait(2.2)
        if way == "stuck" { model.sampleTransport!.faults.neverCloses = true; return leave() }
        if way == "saved" { model.sampleTransport!.unplug(); await wait(0.4); return leave() }
        model.assign(.lb); model.sampleTransport!.unplug(); await wait(0.4)
        check(model.phase != .ready && model.changes.count == 1, "unplugged with an unsaved change")
        for answer in ["keep", "leave"] {
            leave(); await wait(0.9)
            guard let sheet = window.attachedSheet else { return check(false, "the window asks first") }
            click(CGPoint(x: answer == "keep" ? 340 : 200, y: 42), in: sheet)
            if answer == "keep" { await wait(0.8); check(window.isVisible && window.attachedSheet == nil && model.changes.count == 1, "Keep editing keeps the window and the change") }
        }
    }

    /// `--full <folder>`: full screen in light and dark. The top bar must have the window's own color.
    private static func full(_ model: AppModel, to folder: URL) async {
        func wait(_ s: Double) async { try? await Task.sleep(for: .seconds(s)) }
        await wait(0.5)
        let window = NSApp.windows.first { $0.frame.width > 700 }!
        NSApp.activate()
        if !window.styleMask.contains(.fullScreen) { window.toggleFullScreen(nil) }
        model.trySample(); await wait(3)
        for (name, look) in [("dark", NSAppearance.Name.darkAqua), ("light", .aqua)] {
            NSApp.appearance = NSAppearance(named: look); await wait(0.8)
            // In full screen the top bar is a window of its own. Only this app's windows are captured, never the screen.
            guard let bar = NSApp.windows.first(where: { $0 !== window && $0.isVisible && $0.frame.width == window.frame.width && $0.frame.height < 80 }),
                  let top = capture(CGWindowID(bar.windowNumber)), let main = capture(CGWindowID(window.windowNumber)) else { print("FAIL full screen \(name): no top bar found"); continue }
            func color(_ image: CGImage, _ y: Double) -> String {
                let bits = NSBitmapImageRep(cgImage: image), c = bits.colorAt(x: bits.pixelsWide / 4, y: Int(y * Double(bits.pixelsHigh)))!
                return [c.redComponent, c.greenComponent, c.blueComponent, c.alphaComponent].map { String(format: "%02X", Int(($0 * 255).rounded())) }.joined()
            }
            for (n, image) in [("bar", top), ("window", main)] { try? NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])?.write(to: folder.appending(path: "full-\(name)-\(n).png")) }
            let want = color(main, 0.12), got = Set([0.1, 0.5, 0.9].map { color(top, $0) })
            print("\(got == [want] ? "ok  " : "FAIL") full screen \(name): the top bar has the window's color (\(got.sorted().joined(separator: ", ")), window \(want))")
        }
        window.toggleFullScreen(nil); await wait(1.5)
        exit(0)
    }

    static func runIfAsked(_ model: AppModel) {
        setvbuf(stdout, nil, _IOLBF, 0)
        if let i = CommandLine.arguments.firstIndex(of: "--full"), CommandLine.arguments.count > i + 1 {
            let folder = URL(filePath: CommandLine.arguments[i + 1])
            Task { await full(model, to: folder) }
            return
        }
        if let i = CommandLine.arguments.firstIndex(of: "--quit"), CommandLine.arguments.count > i + 1 {
            let way = CommandLine.arguments[i + 1]
            Task { await quit(model, by: way) }
            return
        }
        if let i = CommandLine.arguments.firstIndex(of: "--pictures"), CommandLine.arguments.count > i + 1 {
            let folder = URL(filePath: CommandLine.arguments[i + 1])
            Task { await pictures(model, to: folder) }
            return
        }
        if let i = CommandLine.arguments.firstIndex(of: "--clicks"), CommandLine.arguments.count > i + 1 {
            let folder = URL(filePath: CommandLine.arguments[i + 1])
            Task { await clicks(model, to: folder) }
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
            // A window left in full screen comes back that way.
            if let w = NSApp.windows.first(where: { $0.frame.width > 700 }), w.styleMask.contains(.fullScreen) { w.toggleFullScreen(nil); await wait(2) }
            // The size of the design, whatever the last run left behind.
            NSApp.windows.first { $0.frame.width > 700 }?.setContentSize(NSSize(width: 1080, height: 600)); await wait(0.3)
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
            let stage = find(window.contentView!)!
            func mouse(_ t: NSEvent.EventType, _ p: CGPoint) {
                let e = NSEvent.mouseEvent(with: t, location: p, modifierFlags: [], timestamp: 0, windowNumber: window.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1)!
                switch t { case .leftMouseDown: stage.mouseDown(with: e); case .leftMouseDragged: stage.mouseDragged(with: e); default: stage.mouseUp(with: e) }
            }
            let calm = stage.bounds.size
            sim.pressProfileButton(to: 0); await wait(0.4); await shot("l-status")
            check(model.controllerProfile == 0 && stage.bounds.size == calm, "nothing moves when a status message appears (\(Int(calm.height)) and \(Int(stage.bounds.height)) points)")
            check(model.status?.kind == .info && model.status?.stays == true, "the default profile is explained")
            model.dismiss(model.status!); check(model.status == nil, "and the message can be closed")
            sim.pressProfileButton(to: 1); await wait(0.4); await shot("l-none")
            let half = StageView.welcomeLength / 2
            check(stage.halfAfter.map { abs($0 - half) < 0.1 } ?? false, "interface fades in halfway (\(stage.halfAfter.map { String(format: "%.2f", $0) } ?? "never") of \(StageView.welcomeLength) s)")
            for n in [1, 2, 4, 3] {
                let p = stage.windowPoint(ofPaddle: n)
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
                ("A", .a, "A", 0x10, 0, 0), ("Y", .y, "Y", 0x80, 0, 0), ("Menu", .menu, "menu", 0x04, 0, 0),
                ("D-pad left", .dpadLeft, "left", 0, 0x04, 0), ("LB", .lb, "LB", 0, 0x10, 0), ("left trigger", .lt, "LT", 0, 0, 900),
                ("right stick", .rightStick, "stickR", 0, 0x80, 0),
            ]
            for (title, control, part, b0, b1, lt) in rows {
                sim.setButtons(b0, b1, leftTrigger: lt); await wait([.a, .lt, .rightStick].contains(control) ? 0.8 : 0.15)   // some turn the controller first
                let down = model.held == [control] && stage.lit.contains(part) && stage.isStill
                if control == .a { check(model.face == .front, "pressing a front button turns to the front") }
                await shot("p-\(part)", after: control == .lt ? 0.7 : 0.05)
                sim.setButtons(0, 0); await wait(0.15)
                check(down && model.held.isEmpty && stage.lit.isEmpty && stage.isStill, "\(title) lights up without moving, then goes out")
                if control == .lt { check(model.face == .back, "pulling a trigger turns to the back") }
            }
            model.face = .front; await wait(0.7); await shot("g-blue", after: 0.05)
            model.show(.error, "Use 6 digits, 0–9 and A–F."); await shot("h-code", after: 0.4); model.dismissToast()
            for h in [0.0, 0.25, 0.61] { check(abs((RGB(hue: h).hue ?? 9) - h) < 0.003, "color bar place \(h) keeps its place") }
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
            model.sheet = .quit; await shot("6-quit"); model.sheet = nil; await wait()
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
            check(model.battery == Battery(level: .medium, isCharging: true), "battery shows on connect")
            for (name, status) in [("full", 0x9B), ("low", 0x89), ("empty", 0x88)] as [(String, UInt8)] {
                sim.setStatus(status); await wait(0.15); check(model.battery == Battery(status: status), "battery follows: \(name)"); await shot("b-\(name)", after: 0.2)
            }
            NSApp.appearance = NSAppearance(named: .darkAqua); await shot("b-dark", after: 0.3); NSApp.appearance = NSAppearance(named: .aqua)
            sim.setStatus(0x80); await wait(0.15); check(model.battery == nil, "no battery reported: nothing is shown"); sim.setStatus(0x9A)
            About.show(); await wait(0.5)
            let about = NSApp.windows.first { $0.isVisible && $0.title == "About X-Pad Mapper" }
            let said = About.sections.flatMap(\.1)
            check(about != nil && said.contains(ModelCredit.text), "the About window credits the model")
            check(said.contains(Disclaimer.text) && said.contains(Disclaimer.risk) && said.contains(ModelCredit.logo), "it shows the disclaimer and whose logo it is")
            check(about.map { $0.contentView!.fittingSize.height <= $0.contentView!.frame.height + 1 } == true, "all of it is visible without scrolling")
            NSApp.appearance = NSAppearance(named: .darkAqua); await shot("a-dark", after: 0.3); NSApp.appearance = NSAppearance(named: .aqua); await shot("a-about", after: 0.3); about?.close(); await wait(0.2)
            let w = NSApp.windows.first { $0.frame.width > 700 }!, usual = w.contentLayoutRect.size
            for (name, size) in [("large", NSSize(width: 1500, height: 880)), ("smallest", NSSize(width: 860, height: 600))] {
                w.setContentSize(size); await wait(0.5); await shot("z-\(name)", after: 0.2)
                print("ok   size \(name): controller is \(Int(stage.shareOfWindow * 100))% of the window height")
                check(stage.shareOfWindow <= 0.64, "controller stays within its limit at \(Int(w.frame.width)) x \(Int(w.frame.height))")
            }
            check(Layout(size: CGSize(width: 3840, height: 2160)).drawing <= 1000, "and on a 4K display")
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
            model.trySample(); await wait(0.3)
            check(model.phase != .ready && !model.changes.isEmpty, "the sample can't replace unsaved changes")
            model.revert()
            NSApp.windows.first { $0.frame.width > 700 }?.setContentSize(NSSize(width: 860, height: 600))
            model.trySample(); await wait(2); model.face = .front; await wait(0.7); await shot("8-smallest"); model.face = .back; await wait(0.7); await shot("8-smallest-back")
            exit(0)
        }
    }
}
#endif
