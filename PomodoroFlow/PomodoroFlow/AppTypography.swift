// AppTypography.swift — PomodoroFlow
// Zen Focus: light weights, calm proportions
import SwiftUI

/// AppTypography mirrors DS.Typography for backwards compatibility
enum AppTypography {
    static let displayTimer: Font = DS.Typography.timerDisplay
    static let largeTitle: Font   = DS.Typography.largeTitle
    static let title: Font        = DS.Typography.title
    static let title2: Font       = DS.Typography.title2
    static let title3: Font       = DS.Typography.title3
    static let sectionLabel: Font = DS.Typography.headline
    static let body: Font         = DS.Typography.body
    static let timestamp: Font    = DS.Typography.mono
    static let caption: Font      = DS.Typography.caption
    static let footnote: Font     = DS.Typography.footnote
}
