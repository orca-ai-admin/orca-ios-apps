import SwiftUI

// MARK: - AppTypography bridge
// DS.Fonts is the canonical source of truth.
// AppTypography kept for backward-compat with any remaining references.

enum AppTypography {
    static let largeTitle  = DS.Fonts.title
    static let title3      = DS.Fonts.body
    static let headline    = DS.Fonts.headline
    static let sectionLabel = DS.Fonts.subhead
    static let body        = DS.Fonts.body
    static let footnote    = DS.Fonts.caption
    static let caption     = DS.Fonts.micro
}
