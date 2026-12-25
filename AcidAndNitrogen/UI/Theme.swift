import SwiftUI

enum GameTheme {
    static let acidPurple = Color(red: 0.78, green: 0.30, blue: 1.00)
    static let acidGlow = Color(red: 0.90, green: 0.52, blue: 1.00)
    static let nitrogenGreen = Color(red: 0.23, green: 1.00, blue: 0.60)
    static let nitrogenCyan = Color(red: 0.34, green: 0.92, blue: 1.00)
    static let gold = Color(red: 1.00, green: 0.85, blue: 0.30)
    static let danger = Color(red: 1.00, green: 0.27, blue: 0.42)
    static let deepNavy = Color(red: 0.06, green: 0.07, blue: 0.14)

    static let titleGradient = LinearGradient(
        colors: [acidGlow, Color.white, nitrogenGreen],
        startPoint: .leading,
        endPoint: .trailing
    )

    static func color(hex: String) -> Color {
        var cleaned = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleaned.hasPrefix("#") { cleaned.removeFirst() }
        var rgb: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&rgb)
        let r = Double((rgb >> 16) & 0xFF) / 255.0
        let g = Double((rgb >> 8) & 0xFF) / 255.0
        let b = Double(rgb & 0xFF) / 255.0
        return Color(red: r, green: g, blue: b)
    }

    static func formatTime(_ t: TimeInterval) -> String {
        let total = max(0, Int(t))
        let mins = total / 60
        let secs = total % 60
        return String(format: "%d:%02d", mins, secs)
    }
}

struct GlassPanel<Content: View>: View {
    var borderColor: Color = Color.white.opacity(0.22)
    var cornerRadius: CGFloat = 22
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Color(red: 0.07, green: 0.08, blue: 0.16).opacity(0.86))
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(borderColor, lineWidth: 1.6)
                    )
                    .shadow(color: borderColor.opacity(0.32), radius: 14, x: 0, y: 6)
            )
    }
}

struct NeonButtonStyle: ButtonStyle {
    var primary: Color = GameTheme.acidPurple
    var secondary: Color = GameTheme.nitrogenGreen

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .heavy, design: .rounded))
            .foregroundColor(.white)
            .padding(.horizontal, 22)
            .padding(.vertical, 12)
            .background(
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [primary, secondary.opacity(0.85)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        Capsule()
                            .stroke(Color.white.opacity(0.55), lineWidth: 1.5)
                    )
                    .shadow(color: primary.opacity(configuration.isPressed ? 0.25 : 0.65), radius: configuration.isPressed ? 4 : 12)
            )
            .scaleEffect(configuration.isPressed ? 0.94 : 1.0)
            .animation(.spring(response: 0.18, dampingFraction: 0.65), value: configuration.isPressed)
    }
}
