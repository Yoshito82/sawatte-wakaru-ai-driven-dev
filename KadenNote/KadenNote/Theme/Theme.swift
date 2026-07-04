import SwiftUI

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: alpha
        )
    }
}

/// Figmaデザイン案（ダークテーマ）を踏襲した共通配色・スタイル定義。
enum Theme {
    static let background = Color(hex: 0x0E0F16)
    static let accent = Color(hex: 0x4F5FA8)
    static let cardFill = Color.white.opacity(0.05)
    static let cardBorder = Color.white.opacity(0.07)

    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.6)
    static let textTertiary = Color.white.opacity(0.35)

    enum Status {
        case overdue, urgent, soon, ok

        var tint: Color {
            switch self {
            case .overdue: return Color(hex: 0xFB7185) // rose
            case .urgent: return Color(hex: 0xFBBF24) // amber
            case .soon: return Color(hex: 0x38BDF8) // sky
            case .ok: return Color(hex: 0x2DD4BF) // teal
            }
        }

        var background: Color { tint.opacity(0.16) }
        var border: Color { tint.opacity(0.3) }
    }

    static let cardCornerRadius: CGFloat = 20
}

struct CardBackground: ViewModifier {
    var borderColor: Color = Theme.cardBorder

    func body(content: Content) -> some View {
        content
            .background(Theme.cardFill)
            .clipShape(RoundedRectangle(cornerRadius: Theme.cardCornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cardCornerRadius, style: .continuous)
                    .stroke(borderColor, lineWidth: 1)
            )
    }
}

extension View {
    func cardStyle(borderColor: Color = Theme.cardBorder) -> some View {
        modifier(CardBackground(borderColor: borderColor))
    }
}
