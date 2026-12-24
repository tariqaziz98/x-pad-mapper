import Foundation

/// App colors, kept here so the tests can hold them to WCAG 2.1 AA.
public struct Palette: Equatable, Sendable {
    /// `text` also draws every line and fills what is chosen. `tint` sits behind text on hover.
    public let window, text, muted, tint: RGB
    /// Lines, from quiet to clear: rules between groups, paddle lines, edges of boxes and buttons.
    public let hair, quiet, edge: RGB
    /// For messages. Always paired with a shape and words.
    public let success, error: RGB
    /// How full the battery is. A word says the same beside it.
    public let charged, low, empty: RGB

    public static let light = Palette(
        window: RGB(0xFF, 0xFF, 0xFF), text: RGB(0x11, 0x11, 0x11), muted: RGB(0x66, 0x66, 0x66), tint: RGB(0xED, 0xED, 0xED),
        hair: RGB(0xCF, 0xCF, 0xCF), quiet: RGB(0x8F, 0x8F, 0x8F), edge: RGB(0x76, 0x76, 0x76), success: RGB(0x14, 0x71, 0x3A), error: RGB(0xB3, 0x26, 0x1E),
        charged: RGB(0x2F, 0xA8, 0x64), low: RGB(0xFF, 0xB3, 0x40), empty: RGB(0xD9, 0x3A, 0x30))
    public static let dark = Palette(
        window: RGB(0x0E, 0x0E, 0x0F), text: RGB(0xF2, 0xF2, 0xF2), muted: RGB(0xA6, 0xA6, 0xA6), tint: RGB(0x2A, 0x2A, 0x2C),
        hair: RGB(0x4A, 0x4A, 0x4C), quiet: RGB(0x6E, 0x6E, 0x70), edge: RGB(0x8A, 0x8A, 0x8C), success: RGB(0x5B, 0xD6, 0x8A), error: RGB(0xFF, 0x7A, 0x70),
        charged: RGB(0x5B, 0xD6, 0x8A), low: RGB(0xFF, 0xB3, 0x40), empty: RGB(0xFF, 0x7A, 0x70))
}

public extension RGB {
    var luminance: Double {
        func f(_ v: UInt8) -> Double { let c = Double(v) / 255; return c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4) }
        return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b)
    }
    func contrast(_ o: RGB) -> Double {
        let (a, b) = (luminance, o.luminance)
        return (max(a, b) + 0.05) / (min(a, b) + 0.05)
    }
}
