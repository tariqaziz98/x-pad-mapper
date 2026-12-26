import AppKit
import IOKit
import Observation
import os
import PaddleCore
import ServiceManagement
import SwiftUI

@MainActor @Observable
final class AppModel {
    enum Phase: Equatable {
        case searching(onBluetooth: Bool)
        case connecting
        case needsHelper(waitingForApproval: Bool)
        case failed(String)
        case ready
    }
    enum Sheet { case save, restore, quit }
    /// Which side of the controller is showing: the front has the light, the back has the paddles.
    enum Face { case front, back }

    private(set) var phase: Phase = .searching(onBluetooth: false)
    private(set) var isSample = false
    private(set) var info: ControllerInfo?
    private(set) var saved = Snapshot(pages: [:])
    private(set) var backup: BackupFile?
    private(set) var drafts: [Int: ProfileSettings] = [:]
    private(set) var profile = 1
    private(set) var paddle = 1
    /// What the controller itself is using. 0 is the default profile, nil is not reported yet.
    private(set) var controllerProfile: Int?
    /// Nil until the controller reports one.
    private(set) var battery: Battery?
    private(set) var isWriting = false
    /// Controls held down on the real controller.
    private(set) var held = Set<Control>()
    /// Stick movement goes straight to the 3D view: it changes too often to redraw the window for it.
    @ObservationIgnored var stickMoved: ((Sticks) -> Void)?
    @ObservationIgnored private var sticks = Sticks.rest
    private(set) var notice: String?
    private(set) var toast: Toast?
    /// Confetti in the air, after the secret sequence.
    private(set) var party: UUID?
    @ObservationIgnored private var combo = Combo()
    func endParty(_ id: UUID) { if party == id { party = nil } }
    @ObservationIgnored private var toastTask: Task<Void, Never>?
    /// Waiting for a press on the real controller to set the selected paddle.
    private(set) var listening = false
    @ObservationIgnored private var listenTask: Task<Void, Never>?
    /// Seconds without a press before listening stops.
    @ObservationIgnored var patience = 10.0
    var sheet: Sheet? { didSet { if sheet != nil { stopListening() } } }
    var face = Face.front { didSet { if face == .front { stopListening() } } }
    /// True for a moment after connecting: the model swirls and the real light turns green.
    private(set) var isGreeting = false
    /// The editor stays hidden until the welcome animation is half done.
    private(set) var isRevealed = false
    static let greetingGreen = RGB(0x20, 0xE0, 0x40)

    private var session: ControllerSession?
    #if DEBUG
    private(set) var sampleTransport: SimulatedTransport?
    #endif
    private var listener: Task<Void, Never>?
    private var watcher: Task<Void, Never>?
    private var previewTask: Task<Void, Never>?
    private var shownPreview: RGB?
    private var draftSerial: String?
    private var waitForReplug = false
    private var isQuitting = false
    /// The answer to "Quit without saving?" was yes.
    @ObservationIgnored var quitsAnyway = false
    /// A status message the user closed. It stays away until the message changes.
    private var closedStatus: String?

    // MARK: Derived

    var current: ProfileSettings? { drafts[profile] ?? saved.settings(profile) }
    var changes: [SettingChange] { (1...3).flatMap(changes(in:)) }
    func changes(in p: Int) -> [SettingChange] {
        guard let old = saved.settings(p), let new = drafts[p] else { return [] }
        return SettingChange.between(old, new, profile: p)
    }
    func paddleChanged(_ n: Int) -> Bool { changes(in: profile).contains { $0.item == "P\(n)" } }
    var readOnlyReason: String? {
        guard phase == .ready, let info else { return nil }
        if !info.isFirmwareKnown { return ControllerError.unknownFirmware(info.firmware).localizedDescription }
        if backup == nil { return ControllerError.noBackup.localizedDescription }
        return nil
    }
    var canSave: Bool { phase == .ready && !isWriting && !changes.isEmpty && readOnlyReason == nil }
    var canRestore: Bool { phase == .ready && !isWriting && readOnlyReason == nil }
    var restoreChanges: [SettingChange] {
        guard let original = backup?.snapshot else { return [] }
        return (1...3).flatMap { p -> [SettingChange] in
            guard let now = saved.settings(p), let then = original.settings(p) else { return [] }
            return SettingChange.between(now, then, profile: p)
        }
    }
    var restoreNeeded: Bool {
        guard let original = backup?.snapshot else { return false }
        return (1...3).contains { !saved.matches(original, profile: $0) }
    }

    // MARK: Connecting

    func start() {
        guard watcher == nil else { return }
        if CommandLine.arguments.contains("--sample") { trySample() }
        watcher = Task { [weak self] in
            while !Task.isCancelled {
                await self?.look()
                try? await Task.sleep(for: .seconds(1.5))
            }
        }
    }

    private func look() async {
        guard session == nil, phase != .connecting, !isQuitting else { return }
        guard USBTransport.isControllerPresent else {
            waitForReplug = false
            phase = .searching(onBluetooth: Self.isOnBluetooth())
            return
        }
        if case .needsHelper = phase {
            let status = Self.helper.status
            if status == .enabled { await connect() } else { phase = .needsHelper(waitingForApproval: status == .requiresApproval) }
            return
        }
        if !waitForReplug { await connect() }
    }

    func retry() { Task { await connect() } }

    private func connect() async {
        phase = .connecting
        // Always try without admin rights first.
        do { return try await begin(USBTransport(mode: .direct)) } catch ControllerError.heldByMacOS {
            // Fall through to the helper.
        } catch { return fail(error) }

        let status = Self.helper.status
        guard status == .enabled else {
            phase = .needsHelper(waitingForApproval: status == .requiresApproval)
            return
        }
        do { try await begin(HelperTransport()) } catch { fail(error) }
    }

    private static let log = Logger(subsystem: "local.paddlemapper", category: "app")

    private func fail(_ error: Error) {
        Self.log.error("connect failed: \(error.localizedDescription, privacy: .public)")
        waitForReplug = true
        phase = .failed(error.localizedDescription)
    }

    private func begin(_ transport: any FrameTransport) async throws {
        let s = ControllerSession(transport: transport)
        let info = try await s.connect()
        do {
            saved = try await s.readAll()
        } catch { await s.close(); throw error }
        self.info = info
        Self.log.notice("connected, firmware \(info.firmware, privacy: .public), pages \(self.saved.pages.count)")
        // Without a readable backup, saving stays off.
        backup = isSample
            ? BackupFile(savedAt: .now, info: info, snapshot: saved)
            : try? BackupStore.standard.ensureOriginal(saved, info: info)
        // Unsaved work survives a loose cable, but never moves to another controller.
        if draftSerial != info.serial { drafts = [:] }
        draftSerial = info.serial
        battery = await s.battery
        session = s
        phase = .ready
        notice = nil
        face = .back
        listener = Task { [weak self] in
            for await e in s.events { self?.handle(e) }
        }
        greet()
    }

    func reveal() {
        guard phase == .ready, !isRevealed else { return }
        withAnimation(.easeOut(duration: 0.45)) { isRevealed = true }
    }

    private func greet() {
        isGreeting = true
        updatePreview()
        Task {
            try? await Task.sleep(for: .seconds(1.85))
            isGreeting = false
            reveal()          // in case the animation was cut short
            updatePreview()   // back to the stored color, or to an unsaved one
        }
    }

    private func handle(_ e: ControllerEvent) {
        switch e {
        case .paddlePressed(let n): select(paddle: n)
        case .held(let now):
            let new = now.subtracting(held)
            // The profile button is shown by its own brief press, so keep it out of the way of the rest.
            held = held.contains(.profile) ? now.union([.profile]) : now
            // Turn to where the button is, unless something else needs attention. Bumpers show from both sides.
            if listening { heard(new); return }
            if isRevealed, sheet == nil {
                for c in Control.allCases where new.contains(c) && combo.press(c, at: ProcessInfo.processInfo.systemUptime) { party = UUID() }
            }
            if isRevealed, sheet == nil, !isWriting {
                if new.contains(where: \.isOnFront) { face = .front }
                else if new.contains(where: \.isTrigger), !now.contains(where: \.isOnFront) { face = .back }
            }
        case .sticks(let now):
            func far(_ s: Sticks) -> Bool { max((s.left * s.left).sum(), (s.right * s.right).sum()) > 0.25 }
            // A clear push turns to the front, where the sticks are.
            if far(now), !far(sticks) {
                if listening { wrongInput("Pushing a stick can't be assigned. Click the stick or press another button.") }
                else if isRevealed, sheet == nil, !isWriting { face = .front }
            }
            sticks = now
            stickMoved?(now)
        case .activeProfile(let p):
            if controllerProfile != nil {
                tapProfileButton()
                if listening { heard([.profile]) }
            }
            controllerProfile = p
            closedStatus = nil
            // Only the view changes. Drafts are kept per profile.
            if p > 0 { profile = p }
            updatePreview()
        case .battery(let now): battery = now
        case .disconnected(let why):
            endSession()
            isSample = false
            notice = changes.isEmpty ? why : "\(why) Your unsaved changes are kept."
            phase = .searching(onBluetooth: false)
        }
    }

    /// The controller reports the new profile, not the button itself, so show a short press.
    private func tapProfileButton() {
        held.insert(.profile)
        Task { try? await Task.sleep(for: .milliseconds(220)); held.remove(.profile) }
    }

    private func endSession() {
        stopListening()
        held = []
        sticks = .rest
        stickMoved?(.rest)
        session = nil
        listener?.cancel()
        previewTask?.cancel()
        shownPreview = nil
        controllerProfile = nil
        battery = nil
        isWriting = false
        isGreeting = false
        isRevealed = false
        sheet = nil
        face = .front
    }

    /// The sample replaces what is being edited, so it has to wait while unsaved changes from a real controller are kept.
    var canTrySample: Bool { session == nil && changes.isEmpty }

    func trySample() {
        guard canTrySample else { return }
        isSample = true
        phase = .connecting
        let sim = SimulatedTransport()
        #if DEBUG
        sampleTransport = sim
        #endif
        Task { do { try await begin(sim) } catch { isSample = false; fail(error) } }
    }

    func leaveSample() {
        Task {
            await shutDown()
            isSample = false
            drafts = [:]; draftSerial = nil; notice = nil
            phase = .searching(onBluetooth: false)
        }
    }

    /// For quitting: stop looking for controllers first, so the app doesn't reconnect on its way out.
    func quit() async {
        watcher?.cancel()
        isQuitting = true
        await shutDown()
    }

    func shutDown() async {
        let s = session
        endSession()
        await s?.close()
    }

    // MARK: Helper

    private static var helper: SMAppService { .daemon(plistName: HelperID.plist) }

    func turnOnHelper() {
        // macOS ties the approval to the app's place, and this place is only temporary.
        let place = Bundle.main.bundlePath
        if place.hasPrefix("/Volumes/") || place.contains("/AppTranslocation/") {
            return show(.error, "Move X-Pad Mapper to your Applications folder first. Then open it from there.", stays: true)
        }
        do { try Self.helper.register() } catch {
            // Registering throws until the user approves, so only report other problems.
            if Self.helper.status != .requiresApproval { show(.error, "The helper couldn't be turned on. \(error.localizedDescription)", stays: true) }
        }
        if Self.helper.status == .requiresApproval {
            phase = .needsHelper(waitingForApproval: true)
            SMAppService.openSystemSettingsLoginItems()
        }
    }

    func removeHelper() {
        Task {
            if !isSample { await shutDown() }
            do {
                try await Self.helper.unregister()
                show(.success, "Helper removed.")
            } catch { show(.error, "The helper couldn't be removed. \(error.localizedDescription)", stays: true) }
        }
    }

    // MARK: Editing

    func select(profile p: Int) { stopListening(); profile = p; updatePreview() }
    func select(paddle n: Int) { paddle = n; if phase == .ready { face = .back }; if listening { wait() } }

    func assign(_ b: ButtonCode) { stopListening(); edit { $0.paddles[paddle - 1] = b } }
    func setColor(_ c: ProfileColor) { edit { $0.color = c }; updatePreview() }

    func setBrightness(_ v: Int) { edit { $0.brightness = v }; updatePreview() }

    private func edit(_ change: (inout ProfileSettings) -> Void) {
        guard !isWriting, var s = current else { return }
        change(&s)
        drafts[profile] = s == saved.settings(profile) ? nil : s
        notice = nil
    }

    func revert() {
        guard !isWriting else { return }
        drafts = [:]
        updatePreview()
        say("Unsaved changes removed.")
    }

    /// Lights the real button with this profile's unsaved color. At most about 25 updates a second.
    private func updatePreview() {
        guard session != nil, previewTask == nil else { return }
        previewTask = Task { [weak self] in
            defer { self?.previewTask = nil }
            while let self, let session = self.session, !Task.isCancelled {
                let edited = self.changes(in: self.profile).contains { ["color", "brightness"].contains($0.item) }
                let want = self.isGreeting ? Self.greetingGreen : edited ? self.current?.light : nil
                if want == self.shownPreview || self.isWriting { return }
                self.shownPreview = want
                try? await session.setPreview(want)
                try? await Task.sleep(for: .milliseconds(40))
            }
        }
    }

    // MARK: Writing

    func save() {
        let targets = drafts.keys.sorted().filter { !changes(in: $0).isEmpty }
        var goal = saved
        for p in targets { goal = goal.applying(drafts[p]!, to: p) }
        write(goal, profiles: targets, success: "Saved. The controller's settings were read back and match.")
    }

    func restore() {
        guard let original = backup?.snapshot else { return }
        let targets = (1...3).filter { !saved.matches(original, profile: $0) }
        drafts = [:]
        write(original, profiles: targets, success: "Original settings restored, read back and matched.")
    }

    private func write(_ goal: Snapshot, profiles: [Int], success: String) {
        guard let session, let info, !isWriting, !profiles.isEmpty, readOnlyReason == nil else { return }
        stopListening()
        isWriting = true
        notice = nil
        Task {
            var problem: String?
            do {
                if shownPreview != nil { try await session.setPreview(nil); shownPreview = nil }
                if !isSample { try BackupStore.standard.saveBeforeWrite(saved, info: info) }
                for p in profiles {
                    try await session.write(profile: p, goal, expected: saved)
                    for page in Page.writeOrder(p) { saved.pages[page] = goal.pages[page] }
                    drafts[p] = nil
                }
            } catch { problem = error.localizedDescription }
            // Show what the controller really holds now.
            if let fresh = try? await session.readAll() { saved = fresh }
            isWriting = false
            if let problem { show(.error, problem, stays: true) } else { show(.success, success) }
            updatePreview()
        }
    }

    func reload() {
        guard let session, !isWriting else { return }
        Task {
            do { saved = try await session.readAll(); say("Settings read from the controller.") }
            catch { show(.error, error.localizedDescription, stays: true) }
        }
    }

    // MARK: Setting a paddle by pressing

    var canListen: Bool { phase == .ready && isRevealed && !isWriting && current != nil }

    func toggleListening() {
        if listening { return stopListening() }
        guard canListen else { return }
        face = .back
        dismissToast()
        notice = nil
        listening = true
        wait()
        AccessibilityNotification.Announcement("Press a button on your controller for P\(paddle).").post()
    }

    func stopListening() {
        guard listening else { return }
        listening = false
        listenTask?.cancel()
    }

    /// Starts the countdown again, so it only runs out when nothing is happening.
    private func wait() {
        listenTask?.cancel()
        listenTask = Task { [weak self, patience] in
            try? await Task.sleep(for: .seconds(patience))
            guard !Task.isCancelled, let self, self.listening else { return }
            self.stopListening()
            self.say("No button was pressed, so P\(self.paddle) wasn't changed.")
        }
    }

    /// Something was pressed while listening. Paddles select themselves; anything that fits ends the wait.
    private func heard(_ new: Set<Control>) {
        if let b = Control.allCases.lazy.filter(new.contains).compactMap(\.code).first {
            let same = current?.paddles[paddle - 1] == b
            assign(b)
            show(.success, same ? "P\(paddle) already acts as \(b.name)." : "P\(paddle) now acts as \(b.name). Save to keep it.")
        } else if let c = Control.allCases.first(where: { new.contains($0) && !$0.isPaddle }) {
            wrongInput("\(c.name) can't be assigned. Try A, B, X, Y, the D-pad, LB, RB or a stick click.")
        }
    }

    private func wrongInput(_ text: String) {
        show(.error, text)
        wait()
    }

    // MARK: Messages

    /// What the app is doing or can't do right now, as a message that stays while it is true.
    var status: Toast? {
        guard phase == .ready else { return nil }
        if listening { return Toast(kind: .waiting, text: "Press a button on your controller for P\(paddle)") }
        if isWriting { return Toast(kind: .saving, text: "Saving. Keep the cable plugged in.") }
        let text = readOnlyReason
            ?? (current == nil ? "Profile \(profile) holds data this app doesn't recognize, so it can't be edited." : nil)
            ?? (controllerProfile == 0 ? "The controller is on its default profile, which can't be edited. Press its Profile button to use 1, 2 or 3." : nil)
        guard let text, text != closedStatus else { return nil }
        return Toast(kind: .info, text: text, stays: true)
    }

    func dismiss(_ t: Toast) { if toast == t { dismissToast() } else { closedStatus = t.text } }

    func show(_ kind: Toast.Kind, _ text: String, stays: Bool = false) {
        let t = Toast(kind: kind, text: text, stays: stays)
        toastTask?.cancel()
        toast = t
        AccessibilityNotification.Announcement((kind == .success ? "Success. " : kind == .error ? "Error. " : "") + text).post()
        guard !stays else { return }
        toastTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(kind == .error ? 6 : 4))
            if !Task.isCancelled, self?.toast == t { self?.toast = nil }
        }
    }

    func dismissToast() { toastTask?.cancel(); toast = nil }

    private func say(_ s: String) { show(.info, s) }

    func showBackups() {
        guard let info else { return }
        NSWorkspace.shared.activateFileViewerSelecting([BackupStore.standard.folder(info)])
    }

    // MARK: Bluetooth hint

    private static func isOnBluetooth() -> Bool {
        var it: io_iterator_t = 0
        guard IOServiceGetMatchingServices(kIOMainPortDefault, IOServiceMatching("IOHIDDevice"), &it) == KERN_SUCCESS else { return false }
        defer { IOObjectRelease(it) }
        while case let s = IOIteratorNext(it), s != 0 {
            defer { IOObjectRelease(s) }
            func p(_ k: String) -> Any? { IORegistryEntryCreateCFProperty(s, k as CFString, nil, 0)?.takeRetainedValue() }
            if (p("VendorID") as? Int) == USBTransport.vendorID, let pid = p("ProductID") as? Int, [0x0B05, 0x0B22].contains(pid),
               (p("Transport") as? String)?.contains("Bluetooth") == true { return true }
        }
        return false
    }
}
