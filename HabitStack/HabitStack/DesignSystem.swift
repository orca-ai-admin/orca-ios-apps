import SwiftUI

// MARK: - Design System
// Dark navy, electric blue, contribution graph aesthetic
// Inspired by GitHub contribution graph for life habits

enum DS {

    // MARK: - Colors
    enum Colors {
        static let background    = Color(hex: "0F172A")
        static let surface       = Color(hex: "1E293B")
        static let surfaceRaised = Color(hex: "253347")
        static let border        = Color(hex: "334155")
        static let borderMuted   = Color(hex: "1E293B")

        static let textPrimary   = Color.white
        static let textSecondary = Color(hex: "94A3B8")
        static let textMuted     = Color(hex: "475569")

        static let accent        = Color(hex: "3B82F6") // electric blue
        static let accentMuted   = Color(hex: "1D4ED8")
        static let success       = Color(hex: "10B981") // emerald
        static let warning       = Color(hex: "F59E0B") // amber
        static let danger        = Color(hex: "EF4444") // red

        // Contribution graph — 5 intensity levels (GitHub-style greens)
        static let graph0 = Color(hex: "1E293B") // 0% — empty cell
        static let graph1 = Color(hex: "14532D") // 1–25%
        static let graph2 = Color(hex: "166534") // 26–50%
        static let graph3 = Color(hex: "15803D") // 51–75%
        static let graph4 = Color(hex: "10B981") // 76–100%

        static func graphColor(intensity: Double) -> Color {
            switch intensity {
            case 0:            return graph0
            case 0.001...0.25: return graph1
            case 0.251...0.50: return graph2
            case 0.501...0.75: return graph3
            default:           return graph4
            }
        }

        // Habit accent colors palette (used in creation)
        static let habitPalette: [String] = [
            "3B82F6", // blue
            "10B981", // emerald
            "F59E0B", // amber
            "EF4444", // red
            "8B5CF6", // violet
            "EC4899", // pink
            "06B6D4", // cyan
            "F97316", // orange
            "84CC16", // lime
            "6366F1", // indigo
        ]
    }

    // MARK: - Typography
    enum Typography {
        static func monoNumber(size: CGFloat, weight: Font.Weight = .semibold) -> Font {
            .system(size: size, weight: weight, design: .monospaced)
        }
        static let streakLarge  = Font.system(size: 28, weight: .bold, design: .monospaced)
        static let streakMedium = Font.system(size: 20, weight: .semibold, design: .monospaced)
        static let streakSmall  = Font.system(size: 14, weight: .medium, design: .monospaced)
    }

    // MARK: - Spacing
    enum Spacing {
        static let xs:  CGFloat = 4
        static let sm:  CGFloat = 8
        static let md:  CGFloat = 16
        static let lg:  CGFloat = 24
        static let xl:  CGFloat = 32
        static let xxl: CGFloat = 48
    }

    // MARK: - Corner Radius
    enum Radius {
        static let xs:  CGFloat = 4
        static let sm:  CGFloat = 8
        static let md:  CGFloat = 12
        static let lg:  CGFloat = 16
        static let xl:  CGFloat = 20
        static let full: CGFloat = 999
    }

    // MARK: - Graph Cell
    enum Graph {
        static let cellSize:    CGFloat = 11
        static let cellSpacing: CGFloat = 3
        static let cellRadius:  CGFloat = 2
        static let weeks:       Int     = 15
    }
}

// Color(hex:) is defined in Shared/ColorExtension.swift

// MARK: - View Modifiers
struct CardModifier: ViewModifier {
    var padding: CGFloat = DS.Spacing.md

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(DS.Colors.surface)
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.lg))
            .overlay(
                RoundedRectangle(cornerRadius: DS.Radius.lg)
                    .stroke(DS.Colors.border, lineWidth: 1)
            )
    }
}

extension View {
    func card(padding: CGFloat = DS.Spacing.md) -> some View {
        modifier(CardModifier(padding: padding))
    }
}

// MARK: - Haptics
enum Haptics {
    static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        let gen = UIImpactFeedbackGenerator(style: style)
        gen.impactOccurred()
    }
    static func success() {
        let gen = UINotificationFeedbackGenerator()
        gen.notificationOccurred(.success)
    }
    static func error() {
        let gen = UINotificationFeedbackGenerator()
        gen.notificationOccurred(.error)
    }
}
