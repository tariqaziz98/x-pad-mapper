import Foundation

/// App colors, kept here so the tests can hold them to WCAG 2.1 AA.
public struct Palette: Sendable {
    /// `accent` is for text and outlines, `fill` sits behind `onFill`. `key` is a quiet button.
    public let window, key, text, muted, accent, fill, onFill, warning, leader: RGB
    /// For the two kinds of toast. Always paired with a shape and words.
    public let success, error: RGB
    /// Model materials. The selected paddle uses `highlight`, a pressed one `pressed`.
    public let shell, part, paddle, highlight, pressed: RGB

    public static let light = Palette(
        window: RGB(0xF6, 0xF6, 0xF7), key: RGB(0xE7, 0xE8, 0xEB), text: RGB(0x1B, 0x1D, 0x21), muted: RGB(0x5A, 0x5E, 0x66),
        accent: RGB(0x1D, 0x5F, 0xBF), fill: RGB(0x1D, 0x5F, 0xBF), onFill: RGB(0xFF, 0xFF, 0xFF), warning: RGB(0x8F, 0x3F, 0x00),
        leader: RGB(0x84, 0x88, 0x90), success: RGB(0x14, 0x71, 0x3A), error: RGB(0xC4, 0x25, 0x25), shell: RGB(0x30, 0x32, 0x37), part: RGB(0x1C, 0x1D, 0x20), paddle: RGB(0xB4, 0xB8, 0xBF), highlight: RGB(0x3D, 0x8B, 0xFF), pressed: RGB(0xA9, 0xCF, 0xFF))
    public static let dark = Palette(
        window: RGB(0x1B, 0x1C, 0x1F), key: RGB(0x2E, 0x30, 0x35), text: RGB(0xF1, 0xF2, 0xF4), muted: RGB(0xB0, 0xB4, 0xBC),
        accent: RGB(0x8A, 0xB9, 0xFA), fill: RGB(0x2F, 0x6B, 0xC8), onFill: RGB(0xFF, 0xFF, 0xFF), warning: RGB(0xFF, 0xB5, 0x70),
        leader: RGB(0x8E, 0x92, 0x9B), success: RGB(0x5B, 0xD6, 0x8A), error: RGB(0xFF, 0x86, 0x80), shell: RGB(0x45, 0x48, 0x4F), part: RGB(0x26, 0x28, 0x2C), paddle: RGB(0xC2, 0xC6, 0xCD), highlight: RGB(0x4A, 0x94, 0xFF), pressed: RGB(0xB4, 0xD5, 0xFF))
}

public extension RGB {
    /// The same hue, darker: 1 leaves it as it is, 0 is black.
    func shaded(_ k: Double) -> RGB { RGB(UInt8(Double(r) * k), UInt8(Double(g) * k), UInt8(Double(b) * k)) }
    var luminance: Double {
        func f(_ v: UInt8) -> Double { let c = Double(v) / 255; return c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4) }
        return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b)
    }
    func contrast(_ o: RGB) -> Double {
        let (a, b) = (luminance, o.luminance)
        return (max(a, b) + 0.05) / (min(a, b) + 0.05)
    }
}
