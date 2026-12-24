import Foundation
import os

public enum ControllerEvent: Sendable, Equatable {
    case paddlePressed(Int)      // 1-4
    case activeProfile(Int)      // 0 = default
    case held(Set<Control>)      // everything pressed right now
    case sticks(Sticks)
    case battery(Battery?)       // nil = none reported
    case disconnected(String)
}

/// Talks to one controller: handshake, reads, guarded writes, light preview.
public actor ControllerSession {
    public struct Timing: Sendable {
        public var reply: Duration = .seconds(1)
        public var handshakeReply: Duration = .milliseconds(700)
        public var settle: Duration = .milliseconds(100)
        public var handshakeAttempts = 8
        public init() {}
    }

    public nonisolated let events: AsyncStream<ControllerEvent>
    private let emit: AsyncStream<ControllerEvent>.Continuation
    private let transport: any FrameTransport
    private let timing: Timing

    public private(set) var info: ControllerInfo?
    private var seq: UInt8 = 0
    private var lightSeq: UInt8 = 0
    private var unlockedForPreview = false
    private var ready = false
    private var closed = false
    private var paddleState: [UInt8: UInt8] = [:]
    private var lastProfile: Int?
    private var buttons = Set<Control>()
    private var guideHeld = false
    private var seesPhysicalButtons = false
    private var lastHeld = Set<Control>()
    private var lastSticks = Sticks.rest
    private var seesPhysicalSticks = false
    private var pump: Task<Void, Never>?
    private var lastStatus: UInt8?
    /// The latest report, for whoever starts listening later.
    public private(set) var battery: Battery?
    private static let log = Logger(subsystem: "local.paddlemapper", category: "session")

    private var pending: (id: Int, request: Bytes, resume: CheckedContinuation<Packet, Error>)?
    private var nextID = 0
    private var busy = false
    private var waiters: [CheckedContinuation<Void, Never>] = []

    public init(transport: any FrameTransport, timing: Timing = .init()) {
        self.transport = transport
        self.timing = timing
        (events, emit) = AsyncStream.makeStream(bufferingPolicy: .bufferingNewest(64))
    }

    // MARK: Connection

    public func connect() async throws -> ControllerInfo {
        let (frames, feed) = AsyncStream<TransportEvent>.makeStream()
        let info = try await transport.open { feed.yield($0) }
        self.info = info
        pump = Task { [weak self] in
            for await event in frames { await self?.handle(event) }
        }
        do { try await handshake() } catch { await close(); throw error }
        ready = true
        return info
    }

    private func handshake() async throws {
        for attempt in 1...timing.handshakeAttempts {
            if closed { throw ControllerError.disconnected }
            try await transport.send(GIP.powerOn(nextSeq()))
            if attempt > 2 { try await transport.send(GIP.leaveBluetooth(nextSeq())) }
            try await Task.sleep(for: timing.settle)
            if (try? await request(timeout: timing.handshakeReply) { GIP.initialize($0) }) != nil { return }
        }
        throw ControllerError.noAnswer
    }

    public func close() async {
        guard !closed else { return }
        if unlockedForPreview { try? await setPreview(nil) }
        shutDown()
        await transport.close()
        pump?.cancel()
    }

    private func shutDown() {
        closed = true
        pending?.resume.resume(throwing: ControllerError.disconnected)
        pending = nil
    }

    // MARK: Incoming

    private func handle(_ event: TransportEvent) async {
        switch event {
        case .closed(let reason):
            guard !closed else { return }
            shutDown()
            // Let go of the helper before anyone tries again, or it stays busy with this session.
            await transport.close()
            emit.yield(.disconnected(reason))
        case .frame(let data):
            guard let p = Packet(data) else { return }
            if p.needsAck { try? await transport.send(GIP.ackFor(p)) }
            if let status = p.status, status != lastStatus {
                lastStatus = status
                Self.log.notice("battery status 0x\(String(status, radix: 16), privacy: .public)")
                battery = Battery(status: status)
                emit.yield(.battery(battery))
            }
            if let bits = p.paddles {
                // Both report types can carry the same press; count it once.
                let before = paddleState.values.reduce(0, |)
                paddleState[p.cmd] = bits
                let pressed = bits & ~before
                for i in 0..<4 where pressed & (1 << i) != 0 { emit.yield(.paddlePressed(i + 1)) }
            }
            if let b = p.buttons {
                if p.cmd == GIP.eliteInput {
                    // Some firmware may leave the buttons out of this report, so trust it only once it has shown one.
                    if !b.isEmpty { seesPhysicalButtons = true }
                    if seesPhysicalButtons { buttons = b }
                } else if !seesPhysicalButtons {
                    // This report also contains what paddles are mapped to, so don't mistake those for buttons.
                    buttons = p.paddles == 0 ? b : []
                }
            }
            if let now = p.sticks {
                // The elite report shows the real position, the standard one what the profile makes of it.
                let elite = p.cmd == GIP.eliteInput
                if elite, now != .rest { seesPhysicalSticks = true }
                if elite == seesPhysicalSticks, now != lastSticks { lastSticks = now; emit.yield(.sticks(now)) }
            }
            if let g = p.guidePressed { guideHeld = g }
            reportHeld()
            if let profile = p.activeProfile, profile != lastProfile {
                lastProfile = profile
                emit.yield(.activeProfile(profile))
            }
            if p.cmd == GIP.config, let w = pending, p.answers(w.request) {
                pending = nil
                w.resume.resume(returning: p)
            }
            if p.cmd == GIP.hello, ready {
                // It restarted its session: switch it back on so presses keep arriving.
                try? await transport.send(GIP.powerOn(nextSeq()))
                try? await transport.send(GIP.initialize(nextSeq()))
            }
        }
    }

    private func reportHeld() {
        var held = buttons
        if guideHeld { held.insert(.guide) }
        let bits = paddleState.values.reduce(0, |)
        for (i, c) in Control.paddles.enumerated() where bits & (1 << i) != 0 { held.insert(c) }
        guard held != lastHeld else { return }
        lastHeld = held
        emit.yield(.held(held))
    }

    // MARK: Requests, one at a time

    private func nextSeq() -> UInt8 { seq = seq == 255 ? 1 : seq + 1; return seq }

    private func request(timeout: Duration? = nil, _ build: (UInt8) -> Bytes) async throws -> Packet {
        while busy { await withCheckedContinuation { waiters.append($0) } }
        busy = true
        defer { busy = false; if !waiters.isEmpty { waiters.removeFirst().resume() } }
        if closed { throw ControllerError.disconnected }

        let frame = build(nextSeq())
        nextID += 1
        let id = nextID
        let limit = timeout ?? timing.reply
        let timer = Task { [weak self] in
            try await Task.sleep(for: limit)
            await self?.fail(id, ControllerError.noAnswer)
        }
        defer { timer.cancel() }
        return try await withCheckedThrowingContinuation { c in
            pending = (id, frame, c)
            Task {
                do { try await self.transport.send(frame) } catch { self.fail(id, error) }
            }
        }
    }

    private func fail(_ id: Int, _ error: Error) {
        guard let p = pending, p.id == id else { return }
        pending = nil
        p.resume.resume(throwing: error)
    }

    // MARK: Reading

    public func readAll() async throws -> Snapshot {
        var out = Snapshot(pages: [:])
        for page in Page.all { out.pages[page] = try await read(page) }
        return out
    }

    private func readProfile(_ profile: Int) async throws -> Snapshot {
        var out = Snapshot(pages: [:])
        for page in Page.writeOrder(profile) { out.pages[page] = try await read(page) }
        return out
    }

    private func read(_ page: UInt8) async throws -> Bytes {
        // A controller that has just changed hands can miss a request while it restarts.
        // Asking again is harmless: reading changes nothing.
        var r = Bytes()
        for attempt in 1...4 {
            do { r = try await request { GIP.read($0, page: page) }.payload; break } catch ControllerError.noAnswer where attempt < 4 {
                try await transport.send(GIP.powerOn(nextSeq()))
                _ = try? await request(timeout: timing.handshakeReply) { GIP.initialize($0) }
            }
        }
        guard r.count >= 4, r.count - 4 >= Int(r[3]) else { throw ControllerError.unfamiliar("short reply for page \(hex(page))") }
        return Bytes(r[4..<(4 + Int(r[3]))])
    }

    // MARK: Writing

    /// Writes one profile and reads it back. `expected` is what the caller last read; if the
    /// controller now holds something else, nothing is written. On failure the old pages are put back.
    public func write(profile: Int, _ new: Snapshot, expected: Snapshot) async throws {
        guard let info else { throw ControllerError.disconnected }
        guard info.isFirmwareKnown else { throw ControllerError.unknownFirmware(info.firmware) }
        let before = try await readProfile(profile)
        for s in [before, new] { if let p = s.problem(in: profile) { throw ControllerError.unfamiliar(p) } }
        guard before.matches(expected, profile: profile) else { throw ControllerError.changedElsewhere(profile) }

        do {
            try await store(profile, new)
        } catch {
            let reason = error.localizedDescription
            let restored = (try? await store(profile, before)) != nil
            throw ControllerError.saveFailed(profile: profile, reason: reason, rolledBack: restored)
        }
    }

    private struct NotStored: LocalizedError {
        var errorDescription: String? { "the settings read back didn't match." }
    }

    private func store(_ profile: Int, _ s: Snapshot) async throws {
        _ = try await request { GIP.commit($0) }                 // unlock
        for page in Page.writeOrder(profile) {
            let data = s.pages[page]!
            _ = try await request { GIP.write($0, page: page, data: data) }
        }
        _ = try await request { GIP.initialize($0) }             // reload
        _ = try await request { GIP.commit($0) }                 // keep after power-off
        guard try await readProfile(profile).matches(s, profile: profile) else { throw NotStored() }
    }

    // MARK: Light preview

    /// Shows a color on the real button without saving; nil goes back to the stored color.
    public func setPreview(_ color: RGB?) async throws {
        if closed { throw ControllerError.disconnected }
        if !unlockedForPreview {
            guard color != nil else { return }
            _ = try await request { GIP.commit($0) }
            unlockedForPreview = true
        }
        lightSeq = lightSeq == 255 ? 1 : lightSeq + 1
        try await transport.send(color.map { GIP.preview(lightSeq, $0) } ?? GIP.endPreview(lightSeq))
    }
}
