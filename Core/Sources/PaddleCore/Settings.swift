import Foundation

public enum ProfileColor: Hashable, Codable, Sendable {
    case standard
    case custom(RGB)

    public var name: String {
        switch self {
        case .standard: "Default (white)"
        case .custom(let c): c.hex
        }
    }
    public var displayRGB: RGB {
        switch self {
        case .standard: RGB(255, 255, 255)
        case .custom(let c): c
        }
    }
}

/// The part of a profile this app edits.
public struct ProfileSettings: Equatable, Sendable {
    public var paddles: [ButtonCode]   // P1...P4
    public var color: ProfileColor
    public var brightness: Int         // 0-100
    public init(paddles: [ButtonCode], color: ProfileColor, brightness: Int = 100) {
        self.paddles = paddles; self.color = color; self.brightness = brightness
    }
    /// What to send the real light: color and brightness together.
    public var light: RGB { color.displayRGB.dimmed(to: brightness) }
    /// The same light as an eye sees it, for drawing on screen. Screen values aren't linear like an LED's.
    public var lightOnScreen: RGB {
        let c = color.displayRGB, k = pow(pow(Double(brightness) / 100, 1.47), 1 / 2.2)
        func f(_ v: UInt8) -> UInt8 { UInt8((Double(v) * k).rounded()) }
        return RGB(f(c.r), f(c.g), f(c.b))
    }
}

public struct SettingChange: Identifiable, Equatable, Sendable {
    /// What changed, for drawing it.
    public enum Kind: Equatable, Sendable {
        case paddle(Int, from: ButtonCode, to: ButtonCode)
        case color(from: RGB, to: RGB)
        case brightness(from: Int, to: Int)
    }
    public let profile: Int
    public let kind: Kind
    public let item: String
    public let from: String
    public let to: String
    public var id: String { "\(profile)-\(item)" }
    public var summary: String { "Profile \(profile), \(item): \(from) to \(to)" }

    public static func between(_ old: ProfileSettings, _ new: ProfileSettings, profile: Int) -> [SettingChange] {
        var out: [SettingChange] = []
        for i in 0..<4 where old.paddles[i] != new.paddles[i] {
            out.append(.init(profile: profile, kind: .paddle(i + 1, from: old.paddles[i], to: new.paddles[i]), item: "P\(i + 1)", from: old.paddles[i].name, to: new.paddles[i].name))
        }
        if old.color != new.color {
            out.append(.init(profile: profile, kind: .color(from: old.color.displayRGB, to: new.color.displayRGB), item: "color", from: old.color.name, to: new.color.name))
        }
        if old.brightness != new.brightness {
            out.append(.init(profile: profile, kind: .brightness(from: old.brightness, to: new.brightness), item: "brightness", from: "\(old.brightness)%", to: "\(new.brightness)%"))
        }
        return out
    }
}

/// All twelve profile pages, byte for byte.
public struct Snapshot: Equatable, Sendable {
    public var pages: [UInt8: Bytes]
    public init(pages: [UInt8: Bytes]) { self.pages = pages }

    private enum Offset {
        static let paddles = 1...4
        static let buttons = 5...16
        static let vibration = 28...31
        static let brightness = 44
        static let colorFlag = 45
        static let color = 46
    }

    /// nil when a page does not look like the format we know.
    public func settings(_ profile: Int) -> ProfileSettings? {
        guard problem(in: profile) == nil, let m = pages[Page.map(profile)] else { return nil }
        let color: ProfileColor = m[Offset.colorFlag] == 0xFF
            ? .standard
            : .custom(RGB(m[Offset.color], m[Offset.color + 1], m[Offset.color + 2]))
        return ProfileSettings(paddles: Offset.paddles.compactMap { ButtonCode(rawValue: m[$0]) }, color: color, brightness: Int(m[Offset.brightness]))
    }

    /// Structural check used before any write. Returns a reason if the data is unfamiliar.
    public func problem(in profile: Int) -> String? {
        for page in Page.writeOrder(profile) {
            guard let d = pages[page] else { return "page \(hex(page)) is missing" }
            if let p = Self.problem(page: page, data: d) { return p }
        }
        return nil
    }

    public static func problem(page: UInt8, data d: Bytes) -> String? {
        let name = "page \(hex(page))"
        guard Page.all.contains(page) else { return "\(name) is not a profile page" }
        guard d.count == Page.size(page) else { return "\(name) has an unexpected size" }
        guard d.contains(where: { $0 != 0 }) else { return "\(name) is empty" }
        guard page % 2 == 0 else { return nil }
        for i in 1...16 where ButtonCode(rawValue: d[i]) == nil { return "\(name) has an unknown button code \(hex(d[i]))" }
        guard d[Offset.buttons].contains(where: { $0 != 0 }) else { return "\(name) has no button layout" }
        // High bytes and padding of the stick and trigger ranges are always zero.
        for i in [33, 35, 36, 37, 39, 41, 42, 43] where d[i] != 0 { return "\(name) has an unknown range layout" }
        for i in Offset.vibration where d[i] > 100 && d[i] != 0xFF { return "\(name) has an unknown vibration value" }
        guard d[Offset.brightness] <= 100 else { return "\(name) has an unknown brightness value" }
        guard d[Offset.colorFlag] == 0 || d[Offset.colorFlag] == 0xFF else { return "\(name) has an unknown color format" }
        return nil
    }

    /// Returns a copy with only the changed values replaced. Everything else keeps its bytes,
    /// except the "customized" flag, which Microsoft's app also sets on every page it saves.
    public func applying(_ new: ProfileSettings, to profile: Int) -> Snapshot {
        guard let old = settings(profile), old != new else { return self }
        var out = self
        let map = Page.map(profile)
        for i in 0..<4 { out.pages[map]![1 + i] = new.paddles[i].rawValue }
        if old.color != new.color {
            for page in [map, Page.shiftMap(profile)] {
                switch new.color {
                case .standard: out.pages[page]!.replaceSubrange(45...48, with: [0xFF, 0, 0, 0])
                case .custom(let c): out.pages[page]!.replaceSubrange(45...48, with: [0, c.r, c.g, c.b])
                }
            }
        }
        if old.brightness != new.brightness {
            // Like the color, brightness is stored on both of the profile's mapping pages.
            for page in [map, Page.shiftMap(profile)] { out.pages[page]![Offset.brightness] = UInt8(min(max(new.brightness, 0), 100)) }
        }
        for page in Page.writeOrder(profile) { out.pages[page]![0] |= 0x01 }
        return out
    }

    /// Compares settings, ignoring byte 0, which the controller manages itself.
    public func matches(_ other: Snapshot, profile: Int) -> Bool {
        Page.writeOrder(profile).allSatisfy { p in
            guard let a = pages[p], let b = other.pages[p] else { return false }
            return a.dropFirst() == b.dropFirst()
        }
    }
}

func hex(_ b: UInt8) -> String { String(format: "0x%02X", b) }
