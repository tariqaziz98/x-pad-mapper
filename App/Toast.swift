import PaddleCore
import SwiftUI

/// A short message above the choices. Shape and words say what kind it is, so color is never needed to understand it.
struct Toast: Identifiable, Equatable {
    enum Kind { case success, error, info, waiting, saving }
    var id = UUID()
    let kind: Kind
    let text: String
    /// Waits to be closed. The rest leave on their own.
    var stays = false
}

struct ToastView: View {
    @Environment(\.colorScheme) private var scheme
    let toast: Toast
    let close: () -> Void

    var body: some View {
        let p = scheme.palette
        HStack(spacing: 10) {
            icon.accessibilityHidden(true)
            Text(toast.text).font(.normal).lineSpacing(1).fixedSize(horizontal: false, vertical: true)
            if toast.stays { Button("Close", action: close).buttonStyle(PillStyle(quiet: true, height: 26)).padding(.vertical, -3).padding(.trailing, -8) }
        }
        .foregroundStyle(Color(p.text))
        .padding(.leading, 14).padding(.trailing, 18).padding(.vertical, 9).frame(minHeight: 39)
        .background(Color(p.window), in: .rect(cornerRadius: 20))
        .overlay { RoundedRectangle(cornerRadius: 20).strokeBorder(Color(toast.kind == .error ? p.error : p.text)) }
        .frame(maxWidth: toast.stays ? 560 : 480)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(toast.kind == .success ? "Success" : toast.kind == .error ? "Error" : "Message")
    }

    @ViewBuilder private var icon: some View {
        let p = scheme.palette
        switch toast.kind {
        case .success: badge("M6.2 10.3L8.9 13L13.8 7.4", p.success)
        case .error: badge("M7.2 7.2L12.8 12.8M12.8 7.2L7.2 12.8", p.error)
        case .waiting: LineIcon(kind: .press, size: 26, color: Color(p.text)).frame(height: 20)
        case .saving: Working(size: 18)
        case .info: EmptyView()
        }
    }

    private func badge(_ mark: String, _ color: RGB) -> some View {
        Canvas { g, _ in
            var p = Path(drawing: mark)
            p.addEllipse(in: CGRect(x: 1.6, y: 1.6, width: 16.8, height: 16.8))
            g.stroke(p, with: .color(Color(color)), style: .init(lineWidth: 1.3, lineCap: .round, lineJoin: .round))
        }
        .frame(width: 20, height: 20)
    }
}

/// A thin wheel that turns while the app is busy.
struct Working: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var size: CGFloat = 24
    @State private var turned = false
    var body: some View {
        Circle().stroke(Color(scheme.palette.hair), lineWidth: 1.2)
            .overlay { Circle().trim(from: 0, to: 0.25).stroke(Color(scheme.palette.text), style: .init(lineWidth: 1.7, lineCap: .round)).rotationEffect(.degrees(turned ? 270 : -90)) }
            .padding(2).frame(width: size, height: size)
            .animation(reduceMotion ? nil : .linear(duration: 1).repeatForever(autoreverses: false), value: turned)
            .onAppear { if !reduceMotion { turned = true } }
            .accessibilityHidden(true)
    }
}
