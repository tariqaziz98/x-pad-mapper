// Runs as root, started by launchd only while the app is connected.
// Its whole job: take the controller from macOS, pass allowed frames through, give it back.
// USBTransport.send enforces FramePolicy, so callers can't send anything else.
import Foundation
import PaddleCore

final class Service: NSObject, HelperService, @unchecked Sendable {
    private let transport = USBTransport(mode: .capture)
    weak var connection: NSXPCConnection?

    func open(reply: @escaping (Data?, String?) -> Void) {
        nonisolated(unsafe) let reply = reply
        nonisolated(unsafe) let client = connection?.remoteObjectProxy as? HelperClient
        Task {
            do {
                let info = try await transport.open { event in
                    switch event {
                    case .frame(let f): client?.received(Data(f))
                    case .closed(let why): client?.closed(why)
                    }
                }
                reply(try JSONEncoder().encode(info), nil)
            } catch ControllerError.heldByMacOS {
                reply(nil, "macOS didn't let go of the controller. Unplug it, wait a few seconds, and plug it back in.")
            } catch { reply(nil, error.localizedDescription) }
        }
    }

    func send(_ frame: Data, reply: @escaping (String?) -> Void) {
        nonisolated(unsafe) let reply = reply
        Task {
            do { try await transport.send(Bytes(frame)); reply(nil) } catch { reply(error.localizedDescription) }
        }
    }

    func close(reply: @escaping () -> Void) {
        nonisolated(unsafe) let reply = reply
        Task { await transport.close(); reply() }
    }

    func release() async { await transport.close() }
}

final class Listener: NSObject, NSXPCListenerDelegate, @unchecked Sendable {
    private let lock = NSLock()
    private var busy = false
    private var turn = 0

    private func finish() -> Int { lock.withLock { busy = false; return turn } }
    /// Holds the lock while exiting, so no new connection can slip in.
    private func exitIfIdle(since ended: Int) { lock.withLock { if !busy, turn == ended { exit(0) } } }

    func listener(_ listener: NSXPCListener, shouldAcceptNewConnection c: NSXPCConnection) -> Bool {
        let accepted = lock.withLock { if busy { return false }; busy = true; turn += 1; return true }
        guard accepted else { return false }
        let service = Service()
        service.connection = c
        c.exportedInterface = NSXPCInterface(with: HelperService.self)
        c.exportedObject = service
        c.remoteObjectInterface = NSXPCInterface(with: HelperClient.self)
        c.invalidationHandler = {
            // App quit, crashed or lost the controller: hand it back and be ready for the next connection.
            // Exit after a quiet while. launchd starts us again on demand, but makes a quick restart wait.
            Task {
                await service.release()
                let ended = self.finish()
                try? await Task.sleep(for: .seconds(15))
                self.exitIfIdle(since: ended)
            }
        }
        c.resume()
        return true
    }
}

guard let requirement = HelperID.requirement(for: HelperID.app) else { exit(1) }
let listener = NSXPCListener(machServiceName: HelperID.helper)
listener.setConnectionCodeSigningRequirement(requirement)
let delegate = Listener()
listener.delegate = delegate
listener.resume()
RunLoop.main.run()
