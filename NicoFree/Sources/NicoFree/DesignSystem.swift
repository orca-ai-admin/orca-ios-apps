import SwiftUI

// MARK: - NicoFree Design System
// Visual personality: VICTORIOUS.
// Dark background (this is a battle), gold/amber (achievement, victory), green (health, money).
// Think Nike Run Club meets sobriety. Not medical. Not sad. Triumphant.

enum DS {

    // MARK: - Colors
    enum Colors {
        /// Near-black with warm amber undertone — not cold/clinical
        static let appBackground  = Color(hex: "#1A1510")
        static let cardBackground = Color(hex: "#241E17")
        static let cardElevated   = Color(hex: "#2E2519")

        /// Gold/Amber — primary accent, achievement, victory
        static let gold           = Color(hex: "#F5A623")
        static let goldMuted      = Color(hex: "#C89B3C")
        static let goldGlow       = Color(hex: "#F5A623").opacity(0.28)
        static let goldBorder     = Color(hex: "#F5A623").opacity(0.22)
        static let goldSubtle     = Color(hex: "#F5A623").opacity(0.10)

        /// Green — secondary, health, healing, money
        static let emerald        = Color(hex: "#34C86A")
        static let emeraldMuted   = Color(hex: "#34C86A").opacity(0.60)
        static let emeraldGlow    = Color(hex: "#34C86A").opacity(0.18)

        /// Text hierarchy
        static let textPrimary    = Color.white
        static let textSecondary  = Color.white.opacity(0.68)
        static let textMuted      = Color.white.opacity(0.35)

        /// Semantic
        static let danger         = Color(hex: "#FF5C5C")

        /// Dimmed — upcoming milestones not yet achieved
        static let dimmed         = Color.white.opacity(0.16)
    }

    // MARK: - Typography
    enum Fonts {
        /// Giant streak hero number — thin + massive (Nike timer vibe)
        static func heroNumber(size: CGFloat = 96) -> Font {
            .system(size: size, weight: .thin, design: .rounded)
        }
        /// Kerned label above/below hero number
        static var heroLabel: Font { .system(size: 13, weight: .semibold, design: .rounded) }
        static var title: Font    { .system(size: 26, weight: .bold,    design: .rounded) }
        static var headline: Font { .system(size: 18, weight: .semibold, design: .rounded) }
        static var body: Font     { .system(size: 16, weight: .regular,  design: .rounded) }
        static var subhead: Font  { .system(size: 14, weight: .medium,   design: .rounded) }
        static var caption: Font  { .system(size: 12, weight: .regular,  design: .rounded) }
        static var micro: Font    { .system(size: 10, weight: .medium,   design: .rounded) }
    }

    // MARK: - Radii
    enum Radius {
        static let card: CGFloat   = 18
        static let button: CGFloat = 14
        static let chip: CGFloat   = 10
    }

    // MARK: - Spacing
    enum Space {
        static let xs: CGFloat  = 4
        static let sm: CGFloat  = 8
        static let md: CGFloat  = 16
        static let lg: CGFloat  = 24
        static let xl: CGFloat  = 36
        static let xxl: CGFloat = 48
    }
}

// MARK: - Color from Hex
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r: Double
        let g: Double
        let b: Double
        switch hex.count {
        case 6:
            r = Double((int >> 16) & 0xFF) / 255
            g = Double((int >>  8) & 0xFF) / 255
            b = Double( int        & 0xFF) / 255
        default:
            r = 1; g = 1; b = 1
        }
        self.init(red: r, green: g, blue: b)
    }
}

// MARK: - Gold Card Modifier
struct GoldCardModifier: ViewModifier {
    var glowing: Bool = false

    func body(content: Content) -> some View {
        content
            .background(DS.Colors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.card))
            .overlay(
                RoundedRectangle(cornerRadius: DS.Radius.card)
                    .strokeBorder(
                        glowing ? DS.Colors.gold.opacity(0.55) : DS.Colors.goldBorder,
                        lineWidth: glowing ? 1.5 : 0.75
                    )
            )
            .shadow(color: glowing ? DS.Colors.goldGlow : .clear, radius: 14, y: 4)
    }
}

extension View {
    func goldCard(glowing: Bool = false) -> some View {
        modifier(GoldCardModifier(glowing: glowing))
    }
}

// MARK: - Button Styles

struct GoldPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .bold, design: .rounded))
            .foregroundStyle(DS.Colors.appBackground)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 17)
            .background(configuration.isPressed ? DS.Colors.goldMuted : DS.Colors.gold)
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.button))
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.spring(duration: 0.15), value: configuration.isPressed)
    }
}

struct GoldSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold, design: .rounded))
            .foregroundStyle(DS.Colors.gold)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(DS.Colors.goldSubtle)
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.button))
            .overlay(
                RoundedRectangle(cornerRadius: DS.Radius.button)
                    .strokeBorder(DS.Colors.goldBorder, lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.spring(duration: 0.15), value: configuration.isPressed)
    }
}
