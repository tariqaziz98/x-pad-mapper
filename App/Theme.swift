import PaddleCore
import SwiftUI

extension Color {
    init(_ c: RGB) { self.init(.sRGB, red: Double(c.r) / 255, green: Double(c.g) / 255, blue: Double(c.b) / 255) }
}

extension NSColor {
    convenience init(_ c: RGB) { self.init(srgbRed: Double(c.r) / 255, green: Double(c.g) / 255, blue: Double(c.b) / 255, alpha: 1) }
}

extension ColorScheme { var palette: Palette { self == .dark ? .dark : .light } }

/// The one custom button: a quiet key that fills when chosen.
struct KeyStyle: ButtonStyle {
    var selected: Bool
    func makeBody(configuration: Configuration) -> some View { Key(configuration: configuration, selected: selected) }

    private struct Key: View {
        @Environment(\.colorScheme) private var scheme
        @Environment(\.isFocused) private var focused
        @Environment(\.isEnabled) private var enabled
        @State private var hovering = false
        let configuration: Configuration
        let selected: Bool

        var body: some View {
            let p = scheme.palette
            configuration.label
                .fontWeight(selected ? .semibold : .regular)
                .foregroundStyle(Color(selected ? p.onFill : p.text))
                .background(Color(selected ? p.fill : p.key), in: .rect(cornerRadius: 9))
                .overlay { RoundedRectangle(cornerRadius: 9).fill(Color(p.text)).opacity(configuration.isPressed ? 0.16 : hovering && !selected ? 0.07 : 0) }
                .overlay { if focused { RoundedRectangle(cornerRadius: 12).stroke(Color(p.accent), lineWidth: 2).padding(-3) } }
                .opacity(enabled ? 1 : 0.5)
                .contentShape(.rect)
                .onHover { hovering = $0 && enabled }
        }
    }
}

/// The main action is filled when there is something to do. `quiet` is for the choices beside it.
struct PrimaryPill: ButtonStyle {
    var quiet = false
    var height: CGFloat = 30
    @Environment(\.colorScheme) private var scheme
    @Environment(\.isEnabled) private var enabled
    @Environment(\.isFocused) private var focused
    func makeBody(configuration: Configuration) -> some View {
        let p = scheme.palette
        configuration.label
            .fontWeight(quiet ? .regular : .semibold)
            .foregroundStyle(Color(!enabled ? p.muted : quiet ? p.text : p.onFill))
            .padding(.horizontal, 16).frame(height: height)
            .background(Color(enabled && !quiet ? p.fill : p.key), in: .capsule)
            .overlay { if focused { Capsule().stroke(Color(p.accent), lineWidth: 2).padding(-3) } }
            .opacity(configuration.isPressed ? 0.8 : 1)
            .contentShape(.capsule)
    }
}
