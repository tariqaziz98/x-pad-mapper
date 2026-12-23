import Foundation
import Security

public enum HelperID {
    public static let app = "local.paddlemapper.app"
    public static let helper = "local.paddlemapper.helper"
    public static let plist = "local.paddlemapper.helper.plist"

    /// Only code signed by the same team as the running program, with this identifier.
    public static func requirement(for identifier: String) -> String? {
        var code: SecCode?
        var fixed: SecStaticCode?
        var info: CFDictionary?
        guard SecCodeCopySelf([], &code) == errSecSuccess, let code,
              SecCodeCopyStaticCode(code, [], &fixed) == errSecSuccess, let fixed,
              SecCodeCopySigningInformation(fixed, SecCSFlags(rawValue: kSecCSSigningInformation), &info) == errSecSuccess,
              let team = (info as? [String: Any])?[kSecCodeInfoTeamIdentifier as String] as? String,
              team.allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber) }) else { return nil }
        return "anchor apple generic and identifier \"\(identifier)\" and certificate leaf[subject.OU] = \"\(team)\""
    }
}

@objc public protocol HelperService {
    /// Replies with JSON-encoded ControllerInfo, or a failure code and message.
    func open(reply: @escaping (Data?, String?) -> Void)
    func send(_ frame: Data, reply: @escaping (String?) -> Void)
    func close(reply: @escaping () -> Void)
}

@objc public protocol HelperClient {
    func received(_ frame: Data)
    func closed(_ reason: String)
}

/// Reaches the controller through the privileged helper.
public final class HelperTransport: NSObject, FrameTransport, HelperClient, @unchecked Sendable {
    private let lock = NSLock()
    private var connection: NSXPCConnection?
    private var handler: (@Sendable (TransportEvent) -> Void)?

    public override init() {}

    public func open(_ handler: @escaping @Sendable (TransportEvent) -> Void) async throws -> ControllerInfo {
        guard let requirement = HelperID.requirement(for: HelperID.helper) else {
            throw ControllerError.usb("this copy of the app isn't signed, so it can't use the helper.")
        }
        let c = NSXPCConnection(machServiceName: HelperID.helper, options: .privileged)
        c.setCodeSigningRequirement(requirement)
        c.remoteObjectInterface = NSXPCInterface(with: HelperService.self)
        c.exportedInterface = NSXPCInterface(with: HelperClient.self)
        c.exportedObject = self
        c.invalidationHandler = { [weak self] in self?.closed("The helper stopped.") }
        c.interruptionHandler = { [weak self] in self?.closed("The helper stopped.") }
        lock.withLock { connection = c; self.handler = handler }
        c.resume()
        do {
            return try await call { service, done in
                service.open { data, failure in
                    if let data, let info = try? JSONDecoder().decode(ControllerInfo.self, from: data) { done(.success(info)) }
                    else { done(.failure(ControllerError.helper(failure ?? "The helper sent no answer."))) }
                }
            }
        } catch {
            await close()
            throw error
        }
    }

    public func send(_ frame: Bytes) async throws {
        try await call { service, done in
            service.send(Data(frame)) { failure in
                done(failure.map { .failure(ControllerError.helper($0)) } ?? .success(()))
            }
        }
    }

    public func close() async {
        lock.withLock { handler = nil }
        try? await call { service, done in service.close { done(.success(())) } }
        let c = lock.withLock { let c = connection; connection = nil; return c }
        c?.invalidate()
    }

    public func received(_ frame: Data) { lock.withLock { handler }?(.frame(Bytes(frame))) }

    public func closed(_ reason: String) {
        let h = lock.withLock { let h = handler; handler = nil; return h }
        h?(.closed(reason))
    }

    private func call<T: Sendable>(_ body: @escaping (HelperService, @escaping (Result<T, Error>) -> Void) -> Void) async throws -> T {
        guard let c = lock.withLock({ connection }) else { throw ControllerError.disconnected }
        return try await withCheckedThrowingContinuation { k in
            // XPC calls exactly one of the reply or the error handler.
            let proxy = c.remoteObjectProxyWithErrorHandler { k.resume(throwing: ControllerError.usb($0.localizedDescription)) }
            body(proxy as! HelperService) { k.resume(with: $0) }
        }
    }
}
