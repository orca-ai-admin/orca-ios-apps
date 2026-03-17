import SwiftUI

// MARK: - HydroLog Design System
// Deep ocean aesthetic: feel the clarity of clean water.

enum DS {

    // MARK: - Colors
    enum Colors {
        // Backgrounds
        static let oceanBg      = Color(hex: "0B1929")   // deep ocean black
        static let cardSurface  = Color(hex: "152238")   // lifted card surface
        static let cardBorder   = Color(hex: "1E3A5F").opacity(0.6)

        // Brand
        static let crystalBlue  = Color(hex: "38BDF8")   // clean water primary
        static let cyanLight    = Color(hex: "67E8F9")   // highlight / sparkle
        static let teal         = Color(hex: "14B8A6")   // success / goal met
        static let coral        = Color(hex: "FB923C")   // dehydration warning
        static let deepsea      = Color(hex: "0369A1")   // deep water secondary

        // Semantic
        static let textPrimary  = Color.white
        static let textSecondary = Color.white.opacity(0.60)
        static let textTertiary = Color.white.opacity(0.38)
        static let divider      = Color.white.opacity(0.08)

        // Water gradient
        static let waterGrad = LinearGradient(
            colors: [cyanLight, crystalBlue, deepsea],
            startPoint: .top,
            endPoint: .bottom
        )
        static let waterGradSimple = LinearGradient(
            colors: [crystalBlue.opacity(0.95), deepsea.opacity(0.9)],
            startPoint: .top,
            endPoint: .bottom
        )
        static let heroGrad = LinearGradient(
            colors: [Color(hex: "0C2D4E"), Color(hex: "0B1929")],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    // MARK: - Typography
    enum Fonts {
        static let displayHero = Font.system(size: 72, weight: .bold, design: .rounded)
        static let heroNumber  = Font.system(size: 52, weight: .bold, design: .rounded)
        static let largeTitle  = Font.system(.largeTitle,  design: .rounded, weight: .bold)
        static let title       = Font.system(.title,       design: .rounded, weight: .bold)
        static let title2      = Font.system(.title2,      design: .rounded, weight: .semibold)
        static let title3      = Font.system(.title3,      design: .rounded, weight: .semibold)
        static let headline    = Font.system(.headline,    design: .rounded, weight: .semibold)
        static let body        = Font.system(.body,        design: .rounded, weight: .regular)
        static let subhead     = Font.system(.subheadline, design: .rounded, weight: .regular)
        static let caption     = Font.system(.caption,     design: .rounded, weight: .regular)
        static let footnote    = Font.system(.footnote,    design: .rounded, weight: .regular)
    }

    // MARK: - Spacing
    enum Space {
        static let xs: CGFloat = 6
        static let sm: CGFloat = 10
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }

    // MARK: - Corner Radii
    enum Radius {
        static let sm: CGFloat  = 8
        static let md: CGFloat  = 12
        static let lg: CGFloat  = 16
        static let xl: CGFloat  = 24
        static let full: CGFloat = 9999
    }
}

// MARK: - Color hex initializer
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - View Modifiers
extension View {
    func hydroCard(padding: CGFloat = DS.Space.md) -> some View {
        self
            .padding(padding)
            .background(DS.Colors.cardSurface)
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.lg))
            .overlay(
                RoundedRectangle(cornerRadius: DS.Radius.lg)
                    .strokeBorder(DS.Colors.cardBorder, lineWidth: 1)
            )
    }

    func hydroScreen() -> some View {
        self.background(DS.Colors.oceanBg.ignoresSafeArea())
    }
}

// MARK: - Legacy AppTheme shim (keeps existing code compiling)
struct AppTheme {
    struct Colors {
        static let primary          = DS.Colors.crystalBlue
        static let primaryLight     = DS.Colors.crystalBlue.opacity(0.15)
        static let primaryMedium    = DS.Colors.crystalBlue.opacity(0.3)
        static let secondary        = DS.Colors.cyanLight
        static let accent           = DS.Colors.cyanLight
        static let cardBackground   = DS.Colors.cardSurface
        static let background       = DS.Colors.oceanBg
        static let groupedBackground = DS.Colors.cardSurface
        static let primaryGradient  = DS.Colors.waterGrad
        static let heroGradient     = DS.Colors.waterGradSimple
    }
    struct Fonts {
        static let largeTitle   = DS.Fonts.largeTitle
        static let title        = DS.Fonts.title
        static let title2       = DS.Fonts.title2
        static let headline     = DS.Fonts.headline
        static let body         = DS.Fonts.body
        static let subheadline  = DS.Fonts.subhead
        static let caption      = DS.Fonts.caption
        static let metric       = Font.system(size: 32, weight: .bold, design: .rounded)
        static let metricSmall  = Font.system(size: 22, weight: .semibold, design: .rounded)
    }
    struct Spacing {
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let standard: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
    }
    struct Radius {
        static let small: CGFloat  = 8
        static let medium: CGFloat = 12
        static let large: CGFloat  = 16
        static let card: CGFloat   = 16
        static let button: CGFloat = 12
    }
}

extension View {
    func appCardStyle() -> some View {
        self
            .background(DS.Colors.cardSurface)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.card))
            .shadow(color: .black.opacity(0.25), radius: 8, x: 0, y: 4)
    }
    func primaryButton(color: Color = DS.Colors.crystalBlue) -> some View {
        self
            .font(DS.Fonts.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, DS.Space.sm)
            .background(color)
            .cornerRadius(AppTheme.Radius.button)
    }
}

struct AppStatBadge: View {
    let label: String
    let value: String
    let color: Color
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(AppTheme.Fonts.metricSmall)
                .foregroundStyle(color)
            Text(label)
                .font(AppTheme.Fonts.caption)
                .foregroundStyle(DS.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppTheme.Spacing.xs)
        .background(color.opacity(0.12))
        .cornerRadius(AppTheme.Radius.small)
    }
}

struct AppEmptyState: View {
    let icon: String
    let title: String
    let message: String
    var actionLabel: String? = nil
    var action: (() -> Void)? = nil
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 52))
                .foregroundStyle(DS.Colors.crystalBlue.opacity(0.6))
            Text(title).font(DS.Fonts.title2).foregroundStyle(DS.Colors.textPrimary)
            Text(message).font(DS.Fonts.body).foregroundStyle(DS.Colors.textSecondary)
                .multilineTextAlignment(.center)
            if let label = actionLabel, let action = action {
                Button(label, action: action).primaryButton().padding(.top, 8)
            }
        }
        .padding(DS.Space.xl)
    }
}
