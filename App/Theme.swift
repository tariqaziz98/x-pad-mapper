import PaddleCore
import SwiftUI

extension Color {
    init(_ c: RGB) { self.init(.sRGB, red: Double(c.r) / 255, green: Double(c.g) / 255, blue: Double(c.b) / 255) }
}

extension NSColor {
    convenience init(_ c: RGB) { self.init(srgbRed: Double(c.r) / 255, green: Double(c.g) / 255, blue: Double(c.b) / 255, alpha: 1) }
}

extension ColorScheme { var palette: Palette { self == .dark ? .dark : .light } }

extension Font {
    /// The three sizes of small text the app uses.
    static let small = Font.system(size: 12), smallStrong = Font.system(size: 12, weight: .medium)
    static let normal = Font.system(size: 13), strong = Font.system(size: 13, weight: .medium)
    static let heading = Font.system(size: 18, weight: .medium)
}

/// A ring around whatever the keyboard is on.
private struct FocusRing: ViewModifier {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.isFocused) private var focused
    let radius: CGFloat
    func body(content: Content) -> some View {
        content.overlay { if focused { RoundedRectangle(cornerRadius: radius + 3).stroke(Color(scheme.palette.text), lineWidth: 2).padding(-3) } }
    }
}
extension View { func focusRing(_ radius: CGFloat) -> some View { modifier(FocusRing(radius: radius)) } }

/// A choice without a box of its own. The label decides what it looks like when chosen; this adds hover, press and focus.
struct ChoiceStyle: ButtonStyle {
    var radius: CGFloat = 10
    /// Chosen ones are already solid or outlined, so they don't react to the pointer.
    var quiet = false
    /// How far the hover background reaches past the sides, for labels that line up with something else.
    var outset: CGFloat = 0
    #if DEBUG
    /// For the tour: shows every hover background at once.
    @MainActor static var showsAll = false
    #endif
    func makeBody(configuration: Configuration) -> some View { Choice(configuration: configuration, radius: radius, quiet: quiet, outset: outset) }

    private struct Choice: View {
        @Environment(\.colorScheme) private var scheme
        @Environment(\.isEnabled) private var enabled
        @State private var hovering = false
        let configuration: Configuration
        let radius: CGFloat
        let quiet: Bool
        let outset: CGFloat
        private var lit: Bool {
            #if DEBUG
            if ChoiceStyle.showsAll { return true }
            #endif
            return hovering || configuration.isPressed
        }
        var body: some View {
            configuration.label
                .padding(.horizontal, outset)
                // See-through, so a line behind it still shows.
                .background(Color(scheme.palette.text).opacity(!quiet && lit && enabled ? (scheme == .dark ? 0.12 : 0.07) : 0), in: .rect(cornerRadius: radius))
                .opacity(configuration.isPressed ? 0.7 : 1)
                .focusRing(radius)
                .contentShape(.rect)
                .onHover { hovering = $0 }
                .padding(.horizontal, -outset)
        }
    }
}

/// The main action is solid. `quiet` is for the choices beside it, drawn as an outline.
struct PillStyle: ButtonStyle {
    var quiet = false
    var height: CGFloat = 34
    func makeBody(configuration: Configuration) -> some View { Pill(configuration: configuration, quiet: quiet, height: height) }

    private struct Pill: View {
        @Environment(\.colorScheme) private var scheme
        @Environment(\.isEnabled) private var enabled
        @State private var hovering = false
        let configuration: Configuration
        let quiet: Bool
        let height: CGFloat
        var body: some View {
            let p = scheme.palette, solid = enabled && !quiet
            configuration.label
                .font(height < 30 ? .smallStrong : .strong)
                .foregroundStyle(Color(!enabled ? p.muted : quiet ? p.text : p.window))
                .padding(.horizontal, height < 30 ? 12 : 16).frame(height: height)
                .background(Color(solid ? p.text : quiet && hovering ? p.tint : p.window), in: .capsule)
                .overlay { if !solid { Capsule().strokeBorder(Color(enabled ? p.edge : p.hair)) } }
                .opacity(configuration.isPressed ? 0.7 : solid && hovering ? 0.86 : 1)
                .focusRing(height / 2)
                .contentShape(.capsule)
                .onHover { hovering = $0 }
        }
    }
}
