// Read-only check of the real controller. Never writes settings.
//   paddleprobe          tests access without admin rights
//   sudo paddleprobe     takes the controller from macOS, reads all profiles, gives it back
import Foundation
import PaddleCore

setvbuf(stdout, nil, _IONBF, 0)
let root = geteuid() == 0
print(root ? "Running as admin: capture mode." : "Running without admin: direct mode.")
guard USBTransport.isControllerPresent else {
    print("No Elite Series 2 on USB. Use a data cable (Bluetooth isn't supported).")
    exit(2)
}
let session = ControllerSession(transport: USBTransport(mode: root ? .capture : .direct))
do {
    let info = try await session.connect()
    print("OPENED. Firmware \(info.firmware)\(info.isFirmwareKnown ? "" : " (not checked with this app: saving would be refused)")")
    let snap = try await session.readAll()
    for p in 1...3 {
        if let s = snap.settings(p) {
            let paddles = s.paddles.enumerated().map { "P\($0.offset + 1)=\($0.element.name)" }.joined(separator: "  ")
            print("Profile \(p): \(paddles)  color=\(s.color.name)")
        } else { print("Profile \(p): unfamiliar data: \(snap.problem(in: p) ?? "?")") }
    }
    print("For 15 seconds, press each paddle and the Profile button:")
    let watcher = Task { for await e in session.events { print("  \(e)") } }
    try await Task.sleep(for: .seconds(15))
    watcher.cancel()
    await session.close()
    print("Done. Nothing was written.")
} catch {
    print("FAILED: \(error.localizedDescription)")
    await session.close()
    exit(1)
}
