import PaddleCore
import SwiftUI

/// A short message about something that just happened. Color, shape and words all say whether it went well.
struct Toast: Identifiable, Equatable {
    enum Kind { case success, error }
    let id = UUID()
    let kind: Kind
    let text: String
    /// Real failures wait to be closed. The rest leave on their own.
    let stays: Bool
}

struct ToastView: View {
    @Environment(\.colorScheme) private var scheme
    let toast: Toast
    let close: () -> Void

    var body: some View {
        let p = scheme.palette, good = toast.kind == .success
        HStack(spacing: 10) {
            Image(systemName: good ? "checkmark.circle" : "xmark.circle")
                .font(.title2.weight(.semibold)).foregroundStyle(Color(good ? p.success : p.error))
                .accessibilityHidden(true)
            Text(toast.text).fixedSize(horizontal: false, vertical: true).frame(maxWidth: 420, alignment: .leading).fixedSize(horizontal: toast.text.count < 66, vertical: true)
            if toast.stays {
                Button("Close", action: close).buttonStyle(PrimaryPill(quiet: true, height: 28))
            }
        }
        .foregroundStyle(Color(p.text))
        .padding(.leading, 12).padding(.trailing, toast.stays ? 10 : 16).padding(.vertical, 9)
        .background(Color(p.window), in: .rect(cornerRadius: 21))
        .overlay { RoundedRectangle(cornerRadius: 21).strokeBorder(Color(good ? p.success : p.error).opacity(0.55)) }
        .shadow(color: .black.opacity(scheme == .dark ? 0.5 : 0.16), radius: 14, y: 5)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(good ? "Success" : "Error")
    }
}
