import CryptoKit
import Foundation
import Security

public enum HelperID {
    /// macOS ties an ID to whoever signed it first, so the download has its own and can sit beside a copy built with Xcode.
    static let families = ["local.paddlemapper", "local.xpadmapper"]
    static func family(of identifier: String?) -> String { families.first { identifier?.hasPrefix($0 + ".") == true } ?? families[0] }
    private static let own = signing?[kSecCodeInfoIdentifier as String] as? String
    private static let family = family(of: own)
    public static let app = family + ".app"
    /// In the download, the name ends in a short code made from the helper's contents. macOS approves one exact helper there,
    /// so a changed one must be a new one, and gets its own approval. The app finds the name in its own bundle.
    public static let helper: String = {
        let base = family + ".helper"
        if let own, own.hasPrefix(base) { return own }
        let folder = Bundle.main.bundleURL.appending(path: "Contents/Library/LaunchDaemons")
        let names = (try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? []
        return names.first { $0.hasPrefix(base) && $0.hasSuffix(".plist") }.map { String($0.dropLast(6)) } ?? base
    }()
    public static let plist = helper + ".plist"

    /// How the running program is signed.
    private static let signing: [String: Any]? = {
        var code: SecCode?
        var fixed: SecStaticCode?
        var info: CFDictionary?
        guard SecCodeCopySelf([], &code) == errSecSuccess, let code,
              SecCodeCopyStaticCode(code, [], &fixed) == errSecSuccess, let fixed,
              SecCodeCopySigningInformation(fixed, SecCSFlags(rawValue: kSecCSSigningInformation), &info) == errSecSuccess else { return nil }
        return info as? [String: Any]
    }()

    /// Only code signed by whoever signed the running program, with this identifier. Nil if it isn't properly signed.
    public static func requirement(for identifier: String) -> String? {
        guard let info = signing else { return nil }
        let leaf = (info[kSecCodeInfoCertificates as String] as? [SecCertificate])?.first
        return requirement(for: identifier, team: info[kSecCodeInfoTeamIdentifier as String] as? String,
                           certificate: leaf.map { SecCertificateCopyData($0) as Data })
    }

    /// Builds from Xcode are signed by an Apple team. The download is signed with the project's own certificate,
    /// so there the rule names that exact certificate: only someone with its private key can match it.
    static func requirement(for identifier: String, team: String?, certificate: Data?) -> String? {
        if let team {
            guard !team.isEmpty, team.allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber) }) else { return nil }
            return "anchor apple generic and identifier \"\(identifier)\" and certificate leaf[subject.OU] = \"\(team)\""
        }
        guard let certificate, !certificate.isEmpty else { return nil }
        let hash = Insecure.SHA1.hash(data: certificate).map { String(format: "%02x", $0) }.joined()   // the form this rule language uses
        return "identifier \"\(identifier)\" and certificate leaf = H\"\(hash)\""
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

private final class Late: @unchecked Sendable {
    private let lock = NSLock()
    private var on = false
    var value: Bool { lock.withLock { on } }
    func set() { lock.withLock { on = true } }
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
        // If macOS never starts the helper, no answer comes at all. A normal start can take over 10 seconds.
        let late = Late()
        let limit = Task { try await Task.sleep(for: .seconds(25)); late.set(); c.invalidate() }
        defer { limit.cancel() }
        do {
            return try await call { service, done in
                service.open { data, failure in
                    if let data, let info = try? JSONDecoder().decode(ControllerInfo.self, from: data) { done(.success(info)) }
                    else { done(.failure(ControllerError.helper(failure ?? "The helper sent no answer."))) }
                }
            }
        } catch {
            if late.value {
                lock.withLock { connection = nil; self.handler = nil }
                throw ControllerError.helper("The helper didn't start. Quit X-Pad Mapper and open it again.")
            }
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
