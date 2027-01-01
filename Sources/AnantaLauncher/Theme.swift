import SwiftUI

/// The colours of the official site's first page: near black, deep blue and the blue to cyan button.
enum Ink {
    static let bar = Color(red: 0.07, green: 0.07, blue: 0.075)
    static let ground = Color(red: 0.07, green: 0.08, blue: 0.24)
    static let panel = Color(red: 0.075, green: 0.08, blue: 0.13)
    static let ready = Color(red: 0.47, green: 0.84, blue: 0.62)
    static let waiting = Color(red: 0.96, green: 0.73, blue: 0.38)
    static let blue = Color(red: 0.20, green: 0.52, blue: 0.98)
    static let cyan = Color(red: 0.32, green: 0.78, blue: 0.94)
}

/// The large start button
struct BigButton: View {
    let title: String
    var enabled = true
    let action: () -> Void
    @State private var hover = false

    var body: some View {
        Button(action: action) {
            Text(title).font(.system(size: 21, weight: .bold)).lineLimit(1).minimumScaleFactor(0.7)
                .padding(.horizontal, 10)
                .frame(width: 236, height: 50)
                .foregroundStyle(.white.opacity(enabled ? 1 : 0.7))
                .background(LinearGradient(colors: enabled ? [Ink.blue, Ink.cyan] : [.white.opacity(0.22), .white.opacity(0.14)],
                                           startPoint: .leading, endPoint: UnitPoint(x: 1.25, y: 1)),
                            in: RoundedRectangle(cornerRadius: 4, style: .continuous))
                .brightness(hover && enabled ? 0.06 : 0)
                .shadow(color: .black.opacity(enabled ? 0.3 : 0), radius: 6, y: 2)
        }
        .buttonStyle(.plain).focusable(false)
        .keyboardShortcut(.defaultAction)
        .disabled(!enabled)
        .onHover { hover = $0 }
    }
}

/// One of the light chips under the big button, like the shops on the official site
struct Chip: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.system(size: 12, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.8)
            .foregroundStyle(Color(red: 0.08, green: 0.09, blue: 0.16))
            .padding(.horizontal, 8)
            .frame(maxWidth: .infinity).frame(height: 30)
            .background(.white.opacity(configuration.isPressed ? 0.95 : 0.76), in: RoundedRectangle(cornerRadius: 4, style: .continuous))
            .contentShape(Rectangle())
    }
}

/// Behind everything while there is no video
struct Backdrop: View {
    var body: some View {
        ZStack {
            Ink.ground
            RadialGradient(colors: [Ink.blue.opacity(0.6), .clear], center: UnitPoint(x: 0.3, y: 0.5), startRadius: 0, endRadius: 520)
            RadialGradient(colors: [Ink.cyan.opacity(0.16), .clear], center: UnitPoint(x: 0.05, y: 0.9), startRadius: 0, endRadius: 420)
        }
        .accessibilityHidden(true)
    }
}
