import SwiftUI

enum TerminalTheme {
    static let background = Color(red: 0.043, green: 0.059, blue: 0.094) // #0B0F18
    static let surface = Color(red: 0.082, green: 0.106, blue: 0.161)    // #151B29
    static let surfaceElevated = Color(red: 0.118, green: 0.153, blue: 0.227)
    static let border = Color.white.opacity(0.09)
    static let accentCyan = Color(red: 0.220, green: 0.710, blue: 0.961) // #38B5F5
    static let accentGreen = Color(red: 0.180, green: 0.835, blue: 0.569)
    static let accentAmber = Color(red: 0.980, green: 0.749, blue: 0.247)
    static let accentRed = Color(red: 0.957, green: 0.349, blue: 0.420)
    static let accentPurple = Color(red: 0.659, green: 0.490, blue: 0.980)
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.65)
}

enum Formatters {
    static func currency(_ value: Double) -> String {
        let absVal = abs(value)
        let sign = value < 0 ? "-" : ""
        if absVal >= 1_000_000_000 {
            return String(format: "%@$%.2fB", sign, absVal / 1_000_000_000)
        } else if absVal >= 1_000_000 {
            return String(format: "%@$%.2fM", sign, absVal / 1_000_000)
        } else if absVal >= 1_000 {
            return String(format: "%@$%.1fK", sign, absVal / 1_000)
        } else {
            return String(format: "%@$%.0f", sign, absVal)
        }
    }

    static func compactNumber(_ value: Int) -> String {
        if value >= 1_000_000 {
            return String(format: "%.1fM", Double(value) / 1_000_000)
        } else if value >= 1_000 {
            return String(format: "%.1fk", Double(value) / 1_000)
        }
        return "\(value)"
    }
}

struct GlassCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(14)
            .background(TerminalTheme.surface)
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(TerminalTheme.border, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

struct TagPill: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold, design: .monospaced))
            .foregroundColor(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.15))
            .clipShape(Capsule())
    }
}
