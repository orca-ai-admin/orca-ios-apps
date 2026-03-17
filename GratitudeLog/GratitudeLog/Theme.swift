import SwiftUI

// MARK: - Golden Hour Design System
// GratitudeLog — warm sunset palette, leather journal feel

struct DS {

    // MARK: – Colors
    struct Colors {
        // Backgrounds
        static let background  = Color(r: 0.102, g: 0.090, b: 0.078) // #1A1714
        static let card        = Color(r: 0.161, g: 0.141, b: 0.125) // #292420
        static let cardBright  = Color(r: 0.200, g: 0.176, b: 0.157) // #332D28
        static let navBar      = Color(r: 0.118, g: 0.102, b: 0.090) // #1E1A17

        // Palette
        static let gold        = Color(r: 0.984, g: 0.749, b: 0.141) // #FBBF24
        static let amber       = Color(r: 0.961, g: 0.620, b: 0.043) // #F59E0B
        static let green       = Color(r: 0.525, g: 0.937, b: 0.675) // #86EFAC
        static let cream       = Color(r: 0.996, g: 0.953, b: 0.780) // #FEF3C7
        static let rose        = Color(r: 0.992, g: 0.643, b: 0.686) // #FDA4AF
        static let limeGreen   = Color(r: 0.400, g: 0.850, b: 0.550)

        // Semantic
        static let primary     = gold
        static let border      = gold.opacity(0.20)
        static let borderBright = gold.opacity(0.40)
        static let textMain    = cream
        static let textSub     = cream.opacity(0.60)
        static let textFaint   = cream.opacity(0.35)
        static let divider     = cream.opacity(0.10)
    }

    // MARK: – Gradients
    struct Gradients {
        static let goldShine = LinearGradient(
            colors: [DS.Colors.gold, DS.Colors.amber],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )
        static let heroBackground = LinearGradient(
            colors: [Color(r: 0.18, g: 0.14, b: 0.10), DS.Colors.background],
            startPoint: .top, endPoint: .bottom
        )
        static let cardGlow = LinearGradient(
            colors: [DS.Colors.gold.opacity(0.12), DS.Colors.amber.opacity(0.06)],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )
    }

    // MARK: – Typography
    struct Fonts {
        // Serif — journal entries, warm & editorial
        static func journal(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
            Font.custom("Georgia", size: size).weight(weight)
        }
        static let journalEntry = Font.custom("Georgia", size: 17)
        static let journalTitle = Font.custom("Georgia", size: 22)
        static let journalLg    = Font.custom("Georgia", size: 26)

        // UI — clean rounded sans
        static let hero      = Font.system(size: 32, weight: .bold,     design: .rounded)
        static let title     = Font.system(size: 22, weight: .bold,     design: .rounded)
        static let headline  = Font.system(size: 17, weight: .semibold)
        static let subhead   = Font.system(size: 15, weight: .semibold)
        static let body      = Font.system(size: 15, weight: .regular)
        static let caption   = Font.system(size: 13, weight: .regular)
        static let micro     = Font.system(size: 11, weight: .medium)
        static let metric    = Font.system(size: 38, weight: .bold,     design: .rounded)
        static let metricSm  = Font.system(size: 26, weight: .bold,     design: .rounded)
    }

    // MARK: – Spacing
    struct Space {
        static let xs:  CGFloat = 6
        static let sm:  CGFloat = 12
        static let md:  CGFloat = 16
        static let lg:  CGFloat = 24
        static let xl:  CGFloat = 32
        static let xxl: CGFloat = 48
    }

    // MARK: – Radius
    struct Radius {
        static let sm:   CGFloat = 8
        static let md:   CGFloat = 12
        static let lg:   CGFloat = 16
        static let xl:   CGFloat = 20
        static let pill: CGFloat = 100
    }
}

// MARK: - GratitudeTag

enum GratitudeTag: String, CaseIterable, Codable {
    case people  = "people"
    case health  = "health"
    case work    = "work"
    case nature  = "nature"
    case moment  = "moment"

    var label: String {
        switch self {
        case .people:  "People"
        case .health:  "Health"
        case .work:    "Work"
        case .nature:  "Nature"
        case .moment:  "Small Moments"
        }
    }

    var emoji: String {
        switch self {
        case .people:  "👥"
        case .health:  "💚"
        case .work:    "💼"
        case .nature:  "🌿"
        case .moment:  "✨"
        }
    }

    var gardenColor: Color {
        switch self {
        case .people:  DS.Colors.rose
        case .health:  DS.Colors.green
        case .work:    DS.Colors.amber
        case .nature:  DS.Colors.limeGreen
        case .moment:  DS.Colors.gold
        }
    }
}

// MARK: - View Modifiers

extension View {
    /// Card with warm dark background + golden border
    func goldCard(cornerRadius: CGFloat = DS.Radius.lg) -> some View {
        self
            .background(DS.Colors.card)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(DS.Colors.border, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }

    /// Glowing gold CTA button
    func goldCTAButton() -> some View {
        self
            .font(DS.Fonts.headline)
            .foregroundStyle(.black)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 17)
            .background(DS.Gradients.goldShine)
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.lg))
            .shadow(color: DS.Colors.gold.opacity(0.35), radius: 14, x: 0, y: 6)
    }

    /// Ghost / secondary button
    func ghostCTAButton() -> some View {
        self
            .font(DS.Fonts.subhead)
            .foregroundStyle(DS.Colors.textSub)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 17)
            .background(DS.Colors.card)
            .overlay(
                RoundedRectangle(cornerRadius: DS.Radius.lg)
                    .stroke(DS.Colors.border, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.lg))
    }
}

// MARK: - Color Helper (from individual channels)

private extension Color {
    init(r: Double, g: Double, b: Double, a: Double = 1) {
        self.init(.sRGB, red: r, green: g, blue: b, opacity: a)
    }
}

// MARK: - Backward-compat alias (so existing AppTheme refs don't break)
typealias AppTheme = DS
