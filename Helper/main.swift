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

    func listener(_ listener: NSXPCListener, shouldAcceptNewConnection c: NSXPCConnection) -> Bool {
        let accepted = lock.withLock { if busy { return false }; busy = true; return true }
        guard accepted else { return false }
        let service = Service()
        service.connection = c
        c.exportedInterface = NSXPCInterface(with: HelperService.self)
        c.exportedObject = service
        c.remoteObjectInterface = NSXPCInterface(with: HelperClient.self)
        c.invalidationHandler = {
            // App quit or crashed: hand the controller back, then exit. launchd restarts us on demand.
            Task { await service.release(); exit(0) }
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
