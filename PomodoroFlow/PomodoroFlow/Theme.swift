// Theme.swift — PomodoroFlow
// Compatibility shim — all new code should use DS.*

import SwiftUI

/// Legacy AppTheme — kept for compatibility; new code uses DS.* directly
enum AppTheme {
    enum Colors {
        static let primary         = DS.Colors.focus          // warm amber
        static let primaryLight    = DS.Colors.focus.opacity(0.15)
        static let primaryMedium   = DS.Colors.focus.opacity(0.3)
        static let secondary       = DS.Colors.shortBreak     // sage
        static let accent          = DS.Colors.focus
        static let cardBackground  = DS.Colors.cardBg
        static let background      = DS.Colors.background
        static let groupedBackground = DS.Colors.surfaceLight
    }
    enum Fonts {
        static let largeTitle  = DS.Typography.largeTitle
        static let title       = DS.Typography.title
        static let title2      = DS.Typography.title2
        static let headline    = DS.Typography.headline
        static let body        = DS.Typography.body
        static let subheadline = DS.Typography.subheadline
        static let caption     = DS.Typography.caption
        static let metric      = DS.Typography.title
        static let metricSmall = DS.Typography.title3
    }
    enum Spacing {
        static let xs: CGFloat       = DS.Spacing.xs
        static let sm: CGFloat       = DS.Spacing.sm
        static let standard: CGFloat = DS.Spacing.md
        static let lg: CGFloat       = DS.Spacing.lg
        static let xl: CGFloat       = DS.Spacing.xl
    }
    enum Radius {
        static let small:  CGFloat = DS.Radius.sm
        static let medium: CGFloat = DS.Radius.md
        static let large:  CGFloat = DS.Radius.lg
        static let card:   CGFloat = DS.Radius.lg
        static let button: CGFloat = DS.Radius.md
    }
}

// MARK: - View helpers (kept for compatibility)
extension View {
    func appCardStyle() -> some View {
        self.zenCard()
    }
    func primaryButton(color: Color = DS.Colors.focus) -> some View {
        self
            .font(DS.Typography.headline)
            .foregroundStyle(DS.Colors.background)
            .frame(maxWidth: .infinity)
            .padding(.vertical, DS.Spacing.sm)
            .background(color)
            .cornerRadius(DS.Radius.md)
    }
}

struct AppStatBadge: View {
    let label: String
    let value: String
    let color: Color
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(DS.Typography.title3)
                .foregroundStyle(color)
            Text(label)
                .font(DS.Typography.caption)
                .foregroundStyle(DS.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, DS.Spacing.xs)
        .background(color.opacity(0.12))
        .cornerRadius(DS.Radius.sm)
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
                .foregroundStyle(DS.Colors.focus.opacity(0.7))
            Text(title)
                .font(DS.Typography.title2)
                .foregroundStyle(DS.Colors.textPrimary)
            Text(message)
                .font(DS.Typography.body)
                .foregroundStyle(DS.Colors.textSecondary)
                .multilineTextAlignment(.center)
            if let label = actionLabel, let action = action {
                Button(label, action: action)
                    .primaryButton()
                    .padding(.top, 8)
            }
        }
        .padding(DS.Spacing.xl)
    }
}
