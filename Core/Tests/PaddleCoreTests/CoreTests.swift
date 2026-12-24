import XCTest
@testable import PaddleCore

final class CoreTests: XCTestCase {
    let sample = Snapshot(pages: SimulatedTransport.samplePages)

    func session(_ sim: SimulatedTransport) -> ControllerSession {
        var t = ControllerSession.Timing()
        t.reply = .milliseconds(60); t.handshakeReply = .milliseconds(40); t.settle = .milliseconds(1)
        return ControllerSession(transport: sim, timing: t)
    }
    func edited(_ s: Snapshot, _ profile: Int, _ change: (inout ProfileSettings) -> Void) -> Snapshot {
        var v = s.settings(profile)!; change(&v); return s.applying(v, to: profile)
    }
    func assertThrows(_ expected: ControllerError, _ body: () async throws -> Void) async {
        do { try await body(); XCTFail("no error") } catch { XCTAssertEqual(error as? ControllerError, expected) }
    }

    // Bytes below come from captures of Microsoft's own app.
    func testFramesMatchCaptures() {
        let b = SimulatedTransport.bytes
        XCTAssertEqual(sample.pages[0x20]!, b("11070506040405060708090a0b0c0d0e0f000000000000000000000064646464ff00ff000000ff00ff000000640070ff5d30300000000000"))
        XCTAssertEqual(sample.pages[0x24]!, b("10050704060405060708090a0b0c0d0e0f000000000000000000000064646464ff00ff000000ff00ff00000064ff00000030300000000000"))
        XCTAssertEqual(GIP.read(3, page: 0x20), b("4d100303022038"))
        XCTAssertEqual(GIP.read(5, page: 0x21), b("4d10050302212b"))
        XCTAssertEqual(GIP.initialize(1), b("4d1001020700"))
        XCTAssertEqual(GIP.commit(0x0F), b("4d100f0103"))
        XCTAssertEqual(GIP.write(0x1D, page: 0x20, data: sample.pages[0x20]!), b("4d101d3b012038") + sample.pages[0x20]!)
        XCTAssertEqual(GIP.preview(1, RGB(0x70, 0xFF, 0x5D)), b("0e000105000070ff5d"))
        XCTAssertEqual(GIP.endPreview(5), b("0e0005050100000000"))
        XCTAssertEqual(GIP.ackFor(Packet(b("4d10033c028020") + Bytes(repeating: 0, count: 57))!), b("01200309004d003c0000000000"))
        XCTAssertEqual(Page.writeOrder(1), [0x20, 0x26, 0x21, 0x27])
    }

    func testSettingsDecode() {
        XCTAssertEqual(sample.settings(1), .init(paddles: [.y, .b, .x, .a], color: .custom(RGB(0x70, 0xFF, 0x5D))))
        XCTAssertEqual(sample.settings(3), .init(paddles: [.b, .y, .a, .x], color: .standard))
    }

    func testEditTouchesOnlyChangedBytes() {
        func diff(_ s: Snapshot) -> Set<String> {
            var out = Set<String>()
            for p in Page.all { for i in 0..<Page.size(p) where s.pages[p]![i] != sample.pages[p]![i] { out.insert("\(String(p, radix: 16)):\(i)") } }
            return out
        }
        XCTAssertEqual(diff(edited(sample, 1) { $0.paddles[2] = .lb }), ["20:3"])
        XCTAssertEqual(diff(edited(sample, 1) { $0.color = .custom(RGB(0x71, 0xFF, 0x5D)) }), ["20:46", "26:46"])
        XCTAssertEqual(diff(edited(sample, 1) { $0.brightness = 45 }), ["20:44", "26:44"])
        XCTAssertEqual(edited(sample, 1) { $0.brightness = 45 }.settings(1)?.brightness, 45)
        XCTAssertNil(edited(sample, 1) { $0.brightness = 0 }.problem(in: 1))
        XCTAssertEqual(diff(edited(sample, 2) { $0.paddles[0] = .off }), ["22:1", "22:0", "23:0", "28:0", "29:0"])
        XCTAssertEqual(edited(sample, 1) { _ in }, sample)
    }

    func testHex() {
        XCTAssertEqual(RGB(hex: " #70ff5D "), RGB(0x70, 0xFF, 0x5D))
        for bad in ["", "#fff", "12345g", "+12345", "1234567", "１２３４５６"] { XCTAssertNil(RGB(hex: bad), bad) }
    }

    func testDimmingMatchesCapture() {
        // Microsoft's app: brightness 45 with #FF6D20 previewed as 4f 21 09.
        let c = RGB(0xFF, 0x6D, 0x20).dimmed(to: 45)
        for (got, want) in [(c.r, 0x4F), (c.g, 0x21), (c.b, 0x09)] { XCTAssertEqual(Int(got), want, accuracy: 1) }
        XCTAssertEqual(RGB(1, 2, 3).dimmed(to: 100), RGB(1, 2, 3))
        XCTAssertEqual(RGB(255, 255, 255).dimmed(to: 0), RGB(0, 0, 0))
    }

    func testUnfamiliarDataIsRejected() {
        for (offset, value) in [(1, 0x20), (5, 0x03), (33, 1), (30, 0x80), (44, 0xF0), (45, 7)] as [(Int, UInt8)] {
            var s = sample; s.pages[0x20]![offset] = value
            XCTAssertNotNil(s.problem(in: 1), "offset \(offset)"); XCTAssertNil(s.settings(1)); XCTAssertNil(s.problem(in: 2))
        }
        var s = sample; s.pages[0x21]!.removeLast()
        XCTAssertNotNil(s.problem(in: 1))
    }

    func testPolicyBlocksEverythingElse() {
        XCTAssertTrue(FramePolicy.allows(GIP.powerOn(9)))
        XCTAssertTrue(FramePolicy.allows(GIP.leaveBluetooth(9)))
        let bad: [Bytes] = [
            [], [0x4D], GIP.frame(0x0C, 0x30, 1, [5]), GIP.frame(0x0C, 0x30, 1, [0]),     // firmware
            GIP.frame(0x05, 0x20, 1, [7]), GIP.frame(0x05, 0x20, 1, [4]),                 // reset, off
            GIP.frame(0x4D, 0x10, 1, [4, 0]), GIP.frame(0x1E, 0x10, 1, [0x10, 1]),        // rename, calibrate
            GIP.frame(0x4D, 0x10, 1, [2, 0x40, 56]), GIP.frame(0x4D, 0x10, 1, [2, 0x20, 43]),
            GIP.frame(0x4D, 0x10, 1, [1, 0x20, 56] + Bytes(repeating: 0, count: 56)),     // blank page
            GIP.commit(1) + [0],
        ]
        for f in bad { XCTAssertFalse(FramePolicy.allows(f), "\(f)") }
    }

    func testInputFilterDropsRepeats() {
        var f = InputFilter()
        func elite(_ stick: UInt8, _ paddles: UInt8, _ profile: UInt8) -> Bytes {
            GIP.frame(GIP.eliteInput, 0, 1, Bytes(repeating: 0, count: 6) + Bytes(repeating: stick, count: 8) + [paddles, profile, 0x0A])
        }
        XCTAssertTrue(f.shouldForward(elite(0, 0, 1)))
        XCTAssertFalse(f.shouldForward(elite(9, 0, 1)))
        XCTAssertTrue(f.shouldForward(elite(9, 4, 1)))
        XCTAssertTrue(f.shouldForward(elite(9, 4, 2)))
    }

    func testEveryAssignableButtonCanBePressed() {
        XCTAssertEqual(Set(Control.allCases.compactMap(\.code)), Set(ButtonCode.allCases).subtracting([.off]))
        XCTAssertEqual(Control.allCases.filter { $0.code == nil && !$0.isPaddle }, [.menu, .view, .guide, .profile, .lt, .rt])
    }

    /// The model's license requires this exact credit. If this fails, put the credit back; don't change the test.
    func testModelIsCredited() {
        XCTAssertEqual(ModelCredit.text, #""Xbox Elite Controller" (https://skfb.ly/6UKzY) by Rusfort is licensed under Creative Commons Attribution (http://creativecommons.org/licenses/by/4.0/)."#)
    }

    func testHelperTrustsOnlyTheSameSigner() {
        func rule(_ team: String?, _ cert: Data?) -> String? { HelperID.requirement(for: HelperID.app, team: team, certificate: cert) }
        XCTAssertEqual(rule("AB12", Data([1])), #"anchor apple generic and identifier "local.paddlemapper.app" and certificate leaf[subject.OU] = "AB12""#)
        XCTAssertEqual(rule(nil, Data("abc".utf8)), #"identifier "local.paddlemapper.app" and certificate leaf = H"a9993e364706816aba3e25717850c26c9cd0d89d""#)
        XCTAssertEqual(HelperID.family(of: "local.xpadmapper.helper"), "local.xpadmapper")
        for other in ["local.paddlemapper.app", "local.xpadmapperevil.app", "xctest", nil] { XCTAssertEqual(HelperID.family(of: other), "local.paddlemapper") }
        XCTAssertNil(rule(nil, nil)); XCTAssertNil(rule(nil, Data()))
        XCTAssertNil(rule(#"A" or true"#, nil)); XCTAssertNil(rule("", Data([1])))
    }

    /// A dropped controller must be let go, or the helper stays busy and nothing can connect again.
    func testUnpluggingLetsGoAndReconnects() async throws {
        let sim = SimulatedTransport()
        let first = ControllerSession(transport: sim)
        _ = try await first.connect()
        sim.unplug()
        for await e in first.events { if case .disconnected = e { break } }
        XCTAssertEqual(sim.closes, 1, "let go before saying it is gone")
        let second = ControllerSession(transport: sim)
        _ = try await second.connect()
        let pages = try await second.readAll()
        XCTAssertEqual(pages.pages.count, Page.all.count)
        await second.close()
    }

    func testBattery() async throws {
        XCTAssertEqual(Battery(status: 0x8B), Battery(level: .full, isCharging: false))
        XCTAssertEqual(Battery(status: 0x9A), Battery(level: .medium, isCharging: true))
        XCTAssertEqual(Battery(status: 0x84), Battery(level: .critical, isCharging: false))   // a standard battery
        XCTAssertEqual(Battery(status: 0xA9), Battery(level: .low, isCharging: false))        // charging failed
        XCTAssertEqual([3, 2, 1, 0].map { Battery(level: .init(rawValue: $0)!, isCharging: false).short }, ["100%", "~70%", "~30%", "~10%"])
        XCTAssertEqual(Battery(status: 0x9A)?.text, "about 70%, charging")
        XCTAssertNil(Battery(status: 0x83))                                                   // no battery
        XCTAssertNil(Packet(GIP.frame(GIP.status, 0, 1, [0x8B]))!.status)                     // not a system message
        let sim = SimulatedTransport(); let s = session(sim)
        _ = try await s.connect()
        sim.setStatus(0x89); sim.setStatus(0x89); sim.setStatus(0x80); sim.unplug()
        var got: [Battery?] = []
        for await e in s.events { if case .battery(let b) = e { got.append(b) }; if case .disconnected = e { break } }
        XCTAssertEqual(got, [Battery(level: .medium, isCharging: true), Battery(level: .low, isCharging: false), nil])
    }

    func testCombo() {
        let all: [Control] = [.rb, .rt, .lb, .a, .dpadLeft, .dpadDown, .dpadRight, .dpadUp, .dpadLeft, .dpadDown, .dpadRight, .dpadUp]
        func hits(_ presses: [Control], gap: Double = 0.3) -> Int {
            var c = Combo(); return presses.enumerated().filter { c.press($0.element, at: 100 + Double($0.offset) * gap) }.count
        }
        XCTAssertEqual(hits(all), 1)
        XCTAssertEqual(hits(all + all), 2)
        XCTAssertEqual(hits([.b, .rb] + all), 1)
        XCTAssertEqual(hits([.rb, .rt, .rt] + all.dropFirst(2)), 1)          // trigger flicker
        XCTAssertEqual(hits(Array(all.dropLast())), 0)
        XCTAssertEqual(hits(Array(all.prefix(6)) + [.x] + all.dropFirst(6)), 0)
        XCTAssertEqual(hits(all, gap: 3), 0)
    }

    func testSticks() async throws {
        for bare in [false, true] {
            var f = SimulatedTransport.Faults(); f.eliteReportHasNoButtons = bare
            let sim = SimulatedTransport(faults: f); let s = session(sim)
            _ = try await s.connect()
            sim.setSticks(0.05, -0.05, 0, 0.08)       // resting drift is not movement
            sim.setSticks(1, 0, 0, 0)
            sim.setSticks(1, 0.004, 0, 0)             // jitter
            sim.setSticks(0, 0, 0, -1)
            sim.setSticks(0, 0, 0, 0)
            sim.unplug()
            var got: [Sticks] = []
            for await e in s.events { if case .sticks(let v) = e { got.append(v) }; if case .disconnected = e { break } }
            XCTAssertEqual(got, [Sticks(left: [1, 0]), Sticks(right: [0, -1]), .rest], "bare: \(bare)")
        }
    }

    func testStickFilterOnlyPassesVisibleSteps() {
        var f = InputFilter()
        func report(_ x: Int16) -> Bytes {
            let u = UInt16(bitPattern: x)
            return GIP.frame(GIP.eliteInput, 0, 1, Bytes(repeating: 0, count: 6) + [UInt8(u & 0xFF), UInt8(u >> 8)] + Bytes(repeating: 0, count: 6) + [0, 1, 0x0A])
        }
        XCTAssertTrue(f.shouldForward(report(0)))
        XCTAssertFalse(f.shouldForward(report(2000)))
        let passed = stride(from: 0, through: 32767, by: 7).filter { f.shouldForward(report(Int16($0))) }.count
        XCTAssertEqual(passed, 48)
        XCTAssertTrue(f.shouldForward(report(-32768)))
    }

    func testConnectingNeverWrites() async throws {
        let sim = SimulatedTransport()
        let s = session(sim)
        _ = try await s.connect()
        let read = try await s.readAll()
        XCTAssertEqual(read, sample)
        await s.close()
        XCTAssertFalse(sim.sent.contains { $0[0] == GIP.config && ($0[4] == GIP.opWrite || $0[4] == GIP.opCommit) })
    }

    func testSaveSurvivesPowerOffAndRestoreIsExact() async throws {
        let sim = SimulatedTransport()
        let s = session(sim)
        _ = try await s.connect()
        for round in 0..<20 {
            var now = try await s.readAll()
            for p in 1...3 {
                let next = edited(now, p) { $0.paddles[round % 4] = .rightStick; $0.color = .custom(RGB(1, 2, UInt8(round))) }
                try await s.write(profile: p, next, expected: now)
                now = try await s.readAll()
            }
            XCTAssertEqual(sim.storedPages, now.pages)
            XCTAssertEqual(now.settings(3)?.color, .custom(RGB(1, 2, UInt8(round))))
            for p in 1...3 { try await s.write(profile: p, sample, expected: now) }
            XCTAssertEqual(sim.storedPages, sample.pages, "restore \(round)")
        }
    }

    func testFailedSaveRollsBack() async throws {
        // Lost page: read-back catches it, then the old pages go back.
        var f = SimulatedTransport.Faults(); f.dropWrites = (0x20, 1)
        let sim = SimulatedTransport(faults: f)
        let s = session(sim)
        _ = try await s.connect()
        let next = edited(sample, 1) { $0.paddles[0] = .rb; $0.color = .standard }
        await assertThrows(.saveFailed(profile: 1, reason: "the settings read back didn't match.", rolledBack: true)) {
            try await s.write(profile: 1, next, expected: self.sample)
        }
        XCTAssertEqual(sim.storedPages, sample.pages)
        // Controller stops answering part way: say so honestly.
        sim.faults.writesBeforeSilence = 2
        do { try await s.write(profile: 1, next, expected: sample); XCTFail() } catch {
            guard case .saveFailed(1, _, false)? = error as? ControllerError else { return XCTFail("\(error)") }
        }
    }

    func testRefusals() async throws {
        let next = edited(sample, 1) { $0.paddles[0] = .rb }
        for release in [0x0500, 0x0519, 0x0600] as [UInt16] {
            let sim = SimulatedTransport(firmware: release); let s = session(sim)
            let info = try await s.connect()
            await assertThrows(.unknownFirmware(info.firmware)) { try await s.write(profile: 1, next, expected: self.sample) }
            XCTAssertEqual(sim.storedPages, sample.pages)
        }
        let sim = SimulatedTransport(); let s = session(sim)
        _ = try await s.connect()
        sim.editElsewhere(0x20) { $0[2] = 0x0C }
        await assertThrows(.changedElsewhere(1)) { try await s.write(profile: 1, next, expected: self.sample) }
        sim.editElsewhere(0x20) { $0[2] = 0x55 }
        await assertThrows(.unfamiliar("page 0x20 has an unknown button code 0x55")) { try await s.write(profile: 1, next, expected: self.sample) }
    }

    func testHandshakeRetriesThenGivesUp() async throws {
        var f = SimulatedTransport.Faults(); f.ignoreInits = 3
        let slow = SimulatedTransport(faults: f)
        _ = try await session(slow).connect()
        XCTAssertTrue(slow.sent.contains(GIP.leaveBluetooth(slow.sent.first { $0.count == 5 && $0[3] == 0x0F }![2])))
        f.silent = true
        let dead = session(SimulatedTransport(faults: f))
        await assertThrows(.noAnswer) { _ = try await dead.connect() }
    }

    func testMissedReadsAreRetried() async throws {
        var f = SimulatedTransport.Faults(); f.ignoreReads = 3
        let s = session(SimulatedTransport(faults: f))
        _ = try await s.connect()
        let read = try await s.readAll()
        XCTAssertEqual(read, sample)
        f.ignoreReads = 100
        let dead = session(SimulatedTransport(faults: f))
        _ = try await dead.connect()
        await assertThrows(.noAnswer) { _ = try await dead.readAll() }
    }

    func testEvents() async throws {
        let sim = SimulatedTransport(); let s = session(sim)
        _ = try await s.connect()
        sim.setPaddles(0b0100); sim.setPaddles(0b0101); sim.setPaddles(0)
        sim.pressProfileButton(to: 3); sim.pressProfileButton(to: 0); sim.unplug()
        var got: [ControllerEvent] = []
        for await e in s.events { if case .held = e { continue }; got.append(e); if case .disconnected = e { break } }
        XCTAssertEqual(got, [.activeProfile(1), .battery(Battery(level: .medium, isCharging: true)), .paddlePressed(3), .paddlePressed(1), .activeProfile(3), .activeProfile(0), .disconnected("The controller was unplugged.")])
        await assertThrows(.disconnected) { _ = try await s.readAll() }
    }

    func testHeldButtons() async throws { try await checkHeldButtons(.init()) }

    func testHeldButtonsWithoutEliteReport() async throws {
        var f = SimulatedTransport.Faults(); f.eliteReportHasNoButtons = true
        try await checkHeldButtons(f)
    }

    private func checkHeldButtons(_ faults: SimulatedTransport.Faults) async throws {
        let sim = SimulatedTransport(faults: faults); let s = session(sim)
        _ = try await s.connect()
        sim.setButtons(0x10, 0)                       // A
        sim.setButtons(0x10, 0x11)                    // + D-pad up, LB
        sim.setButtons(0, 0, leftTrigger: 100)        // resting trigger noise doesn't count
        sim.setButtons(0, 0, leftTrigger: 900)
        sim.setButtons(0, 0)
        sim.setPaddles(0b0010); sim.setPaddles(0)     // P2 is P2, not the button it is mapped to
        sim.setGuide(true); sim.setGuide(false)
        sim.unplug()
        var got: [Set<Control>] = []
        for await e in s.events { if case .held(let h) = e { got.append(h) }; if case .disconnected = e { break } }
        XCTAssertEqual(got, [[.a], [.a, .dpadUp, .lb], [], [.lt], [], [.p2], [], [.guide], []])
    }

    func testFirmwareFramesAreNotInput() {
        let p = Packet(GIP.frame(GIP.eliteInput, 0x30, 1, Bytes(repeating: 0xFF, count: 17)))!
        XCTAssertNil(p.paddles); XCTAssertNil(p.buttons)
    }

    func testPreviewIsNotStored() async throws {
        let sim = SimulatedTransport(); let s = session(sim)
        _ = try await s.connect()
        try await s.setPreview(RGB(9, 8, 7))
        XCTAssertEqual(sim.previewedLight, RGB(9, 8, 7))
        try await s.setPreview(nil)
        XCTAssertNil(sim.previewedLight)
        XCTAssertEqual(sim.storedPages, sample.pages)
    }

    func testBackupIsNeverOverwritten() throws {
        let root = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let store = BackupStore(root: root)
        let info = ControllerInfo(productID: 0x0B00, release: 0x0517, serial: "../AB 12")
        XCTAssertEqual(store.folder(info).lastPathComponent, "AB12")
        XCTAssertEqual(try store.ensureOriginal(sample, info: info).snapshot, sample)
        let changed = edited(sample, 1) { $0.paddles[0] = .off }
        XCTAssertEqual(try store.ensureOriginal(changed, info: info).snapshot, sample)
        try store.saveBeforeWrite(changed, info: info); try store.saveBeforeWrite(changed, info: info)
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: store.folder(info).path).count, 3)
        // A damaged backup blocks saving; it is not replaced.
        try Data("x".utf8).write(to: store.folder(info).appending(path: "original.json"))
        XCTAssertThrowsError(try store.ensureOriginal(sample, info: info))
    }

    func testContrast() {
        for p in [Palette.light, .dark] {
            for bg in [p.window, p.tint] { for fg in [p.text, p.muted] { XCTAssertGreaterThanOrEqual(fg.contrast(bg), 4.5) } }
            for c in [p.success, p.error] { XCTAssertGreaterThanOrEqual(c.contrast(p.window), 4.5) }
            // Lines that carry meaning: paddle lines, boxes and buttons. Rules between groups are only decoration.
            for c in [p.quiet, p.edge] { XCTAssertGreaterThanOrEqual(c.contrast(p.window), 3) }
        }
    }
}
