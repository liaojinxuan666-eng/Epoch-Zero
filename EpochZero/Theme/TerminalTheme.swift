import SwiftUI
import UIKit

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

    static func color(hex: String) -> Color {
        var cleaned = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleaned.hasPrefix("#") {
            cleaned.removeFirst()
        }
        guard cleaned.count == 6, let rgb = UInt64(cleaned, radix: 16) else {
            return accentCyan
        }
        let r = Double((rgb & 0xFF0000) >> 16) / 255.0
        let g = Double((rgb & 0x00FF00) >> 8) / 255.0
        let b = Double(rgb & 0x0000FF) / 255.0
        return Color(red: r, green: g, blue: b)
    }
}

enum Haptics {
    static func light() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
    static func medium() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }
    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
    static func warning() {
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }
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
    let accentBorder: Color?
    let content: Content

    init(accentBorder: Color? = nil, @ViewBuilder content: () -> Content) {
        self.accentBorder = accentBorder
        self.content = content()
    }

    var body: some View {
        content
            .padding(14)
            .background(
                LinearGradient(
                    colors: [TerminalTheme.surface, TerminalTheme.surface.opacity(0.92)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(accentBorder?.opacity(0.45) ?? TerminalTheme.border, lineWidth: 1)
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

struct SparklineChart: View {
    let values: [Double]
    let color: Color

    var body: some View {
        GeometryReader { geo in
            let safeValues = values.isEmpty ? [0.0] : values
            let maxVal = max(safeValues.max() ?? 1, 1)
            let minVal = min(safeValues.min() ?? 0, maxVal * 0.85)
            let range = max(maxVal - minVal, 1)

            ZStack {
                Path { path in
                    guard safeValues.count > 1 else { return }
                    for (index, val) in safeValues.enumerated() {
                        let x = geo.size.width * CGFloat(index) / CGFloat(safeValues.count - 1)
                        let normalized = (val - minVal) / range
                        let y = geo.size.height * (1.0 - CGFloat(normalized))
                        if index == 0 {
                            path.move(to: CGPoint(x: x, y: geo.size.height))
                            path.addLine(to: CGPoint(x: x, y: y))
                        } else {
                            path.addLine(to: CGPoint(x: x, y: y))
                        }
                    }
                    path.addLine(to: CGPoint(x: geo.size.width, y: geo.size.height))
                    path.closeSubpath()
                }
                .fill(
                    LinearGradient(
                        colors: [color.opacity(0.32), color.opacity(0.02)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

                Path { path in
                    for (index, val) in safeValues.enumerated() {
                        let x = safeValues.count > 1 ? geo.size.width * CGFloat(index) / CGFloat(safeValues.count - 1) : geo.size.width / 2
                        let normalized = (val - minVal) / range
                        let y = geo.size.height * (1.0 - CGFloat(normalized))
                        if index == 0 {
                            path.move(to: CGPoint(x: x, y: y))
                        } else {
                            path.addLine(to: CGPoint(x: x, y: y))
                        }
                    }
                }
                .stroke(color, style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
            }
        }
    }
}

struct PipelineStageDots: View {
    let stage: TrainingPipelineStage

    private var activeIndex: Int {
        switch stage {
        case .pretraining: return 0
        case .awaitingMidTraining, .midTraining: return 1
        case .awaitingSFT, .sft: return 2
        case .awaitingPostTraining, .postTraining: return 3
        case .awaitingRedTeam, .redTeaming: return 4
        }
    }

    private let labels = ["预训", "退火", "SFT", "RL", "红队"]

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<5, id: \.self) { idx in
                HStack(spacing: 3) {
                    Circle()
                        .fill(idx < activeIndex ? TerminalTheme.accentGreen : (idx == activeIndex ? TerminalTheme.accentCyan : TerminalTheme.surfaceElevated))
                        .frame(width: 7, height: 7)
                    Text(labels[idx])
                        .font(.system(size: 9, weight: idx == activeIndex ? .bold : .medium, design: .monospaced))
                        .foregroundColor(idx <= activeIndex ? .white : TerminalTheme.textSecondary)
                }
                if idx < 4 {
                    Rectangle()
                        .fill(idx < activeIndex ? TerminalTheme.accentGreen.opacity(0.6) : TerminalTheme.border)
                        .frame(height: 1)
                }
            }
        }
    }
}
