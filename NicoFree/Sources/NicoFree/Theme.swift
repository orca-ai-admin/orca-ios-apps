import SwiftUI

// MARK: - AppTheme bridge
// DesignSystem.swift is the canonical source of truth.
// AppTheme is kept so legacy view references compile unchanged.

enum AppTheme {
    enum Colors {
        static let appBackground    = DS.Colors.appBackground
        static let cardBackground   = DS.Colors.cardBackground
        static let groupedBackground = DS.Colors.appBackground
        static let primary          = DS.Colors.gold
        static let secondary        = DS.Colors.emerald
        static let primaryGradient  = LinearGradient(
            colors: [DS.Colors.appBackground, DS.Colors.cardElevated],
            startPoint: .top, endPoint: .bottom
        )
        static let heroGradient = LinearGradient(
            colors: [DS.Colors.cardElevated, DS.Colors.appBackground],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )
    }
    enum Radius {
        static let card: CGFloat   = DS.Radius.card
        static let button: CGFloat = DS.Radius.button
    }
    enum Spacing {
        static let md: CGFloat = DS.Space.md
        static let lg: CGFloat = DS.Space.lg
    }
}
