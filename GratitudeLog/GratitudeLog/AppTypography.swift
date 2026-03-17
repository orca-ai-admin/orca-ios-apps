import SwiftUI

/// AppTypography — thin bridge forwarding to DS.Fonts
/// Keeps older references compiling while DS is the source of truth.
enum AppTypography {
    // Serif entry text
    static let contentLarge: Font  = DS.Fonts.journalLg
    static let contentTitle: Font  = DS.Fonts.journalTitle
    static let contentBody: Font   = DS.Fonts.journalEntry

    // UI text
    static let largeTitle: Font    = DS.Fonts.hero
    static let title: Font         = DS.Fonts.title
    static let title2: Font        = Font.system(size: 20, weight: .semibold, design: .rounded)
    static let title3: Font        = Font.system(size: 18, weight: .semibold)
    static let sectionLabel: Font  = DS.Fonts.headline
    static let body: Font          = DS.Fonts.body
    static let caption: Font       = DS.Fonts.caption
    static let footnote: Font      = DS.Fonts.micro
}
