// DesignSystem.swift — PomodoroFlow
// ZEN FOCUS design language: candlelit study, warm dark, calm everywhere

import SwiftUI

// MARK: - Color Palette
enum DS {
    enum Colors {
        // Backgrounds
        static let background    = Color(hex: "#1A1412")   // candlelit dark
        static let cardBg        = Color(hex: "#2A221C")   // dark walnut card
        static let cardBorder    = Color(hex: "#3D3028")   // subtle warm border
        static let surfaceLight  = Color(hex: "#241E18")   // slightly lifted surface

        // Session States
        static let focus         = Color(hex: "#E8A838")   // warm amber — focus
        static let shortBreak    = Color(hex: "#6EE7B7")   // cool sage — short break
        static let longBreak     = Color(hex: "#F9A8D4")   // muted rose — long break

        // Text
        static let textPrimary   = Color(hex: "#FEF3C7")   // cream
        static let textSecondary = Color(hex: "#A89880")   // warm muted
        static let textTertiary  = Color(hex: "#6B5A48")   // very muted

        // Utility
        static let separator     = Color(hex: "#3D3028")
        static let overlay       = Color.black.opacity(0.4)
    }

    enum Typography {
        static let timerDisplay: Font = .system(size: 80, weight: .light, design: .default)
        static let timerMedium: Font  = .system(size: 64, weight: .light, design: .default)
        static let largeTitle: Font   = .system(size: 34, weight: .semibold, design: .default)
        static let title: Font        = .system(size: 28, weight: .medium, design: .default)
        static let title2: Font       = .system(size: 22, weight: .medium, design: .default)
        static let title3: Font       = .system(size: 18, weight: .medium, design: .default)
        static let headline: Font     = .system(size: 17, weight: .semibold, design: .default)
        static let body: Font         = .system(size: 17, weight: .regular, design: .default)
        static let callout: Font      = .system(size: 16, weight: .regular, design: .default)
        static let subheadline: Font  = .system(size: 15, weight: .regular, design: .default)
        static let footnote: Font     = .system(size: 13, weight: .regular, design: .default)
        static let caption: Font      = .system(size: 12, weight: .regular, design: .default)
        static let caption2: Font     = .system(size: 11, weight: .regular, design: .default)
        // Monospaced for secondary timer contexts
        static let mono: Font         = .system(size: 17, weight: .light, design: .monospaced)
    }

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs:  CGFloat = 8
        static let sm:  CGFloat = 12
        static let md:  CGFloat = 16
        static let lg:  CGFloat = 24
        static let xl:  CGFloat = 32
        static let xxl: CGFloat = 48
    }

    enum Radius {
        static let sm:     CGFloat = 8
        static let md:     CGFloat = 12
        static let lg:     CGFloat = 16
        static let xl:     CGFloat = 20
        static let pill:   CGFloat = 100
    }

    enum Shadow {
        static let soft = (color: Color.black.opacity(0.3), radius: CGFloat(8), x: CGFloat(0), y: CGFloat(4))
        static let glow = (color: DS.Colors.focus.opacity(0.3), radius: CGFloat(20), x: CGFloat(0), y: CGFloat(0))
    }
}

// MARK: - Session Color Helper
extension SessionType {
    var zenColor: Color {
        switch self {
        case .work:       return DS.Colors.focus
        case .shortBreak: return DS.Colors.shortBreak
        case .longBreak:  return DS.Colors.longBreak
        }
    }

    var zenLabel: String {
        switch self {
        case .work:       return "Focus"
        case .shortBreak: return "Short Break"
        case .longBreak:  return "Long Break"
        }
    }

    var zenIcon: String {
        switch self {
        case .work:       return "flame"
        case .shortBreak: return "cup.and.saucer"
        case .longBreak:  return "leaf"
        }
    }
}

// MARK: - Color from Hex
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
        self.init(.sRGB,
                  red:   Double(r) / 255,
                  green: Double(g) / 255,
                  blue:  Double(b) / 255,
                  opacity: Double(a) / 255)
    }
}

// MARK: - Zen View Modifiers
struct ZenCardModifier: ViewModifier {
    var padding: CGFloat = DS.Spacing.md
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(DS.Colors.cardBg)
            .cornerRadius(DS.Radius.lg)
            .overlay(
                RoundedRectangle(cornerRadius: DS.Radius.lg)
                    .stroke(DS.Colors.cardBorder, lineWidth: 1)
            )
    }
}

extension View {
    func zenCard(padding: CGFloat = DS.Spacing.md) -> some View {
        modifier(ZenCardModifier(padding: padding))
    }

    func zenBackground() -> some View {
        self.background(DS.Colors.background.ignoresSafeArea())
    }
}

// MARK: - Ambient Glow Modifier
struct AmberGlowModifier: ViewModifier {
    let color: Color
    let intensity: Double
    func body(content: Content) -> some View {
        content
            .shadow(color: color.opacity(intensity * 0.5), radius: 12, x: 0, y: 0)
            .shadow(color: color.opacity(intensity * 0.25), radius: 24, x: 0, y: 0)
    }
}

extension View {
    func softGlow(_ color: Color, intensity: Double = 1.0) -> some View {
        modifier(AmberGlowModifier(color: color, intensity: intensity))
    }
}

// MARK: - Preset Durations
enum TimerPreset: String, CaseIterable, Identifiable {
    case classic   = "Classic"
    case deepWork  = "Deep Work"
    case sprint    = "Sprint"
    case custom    = "Custom"

    var id: String { rawValue }

    var focusMinutes: Int {
        switch self {
        case .classic:  return 25
        case .deepWork: return 50
        case .sprint:   return 15
        case .custom:   return 0  // user-defined
        }
    }

    var shortBreakMinutes: Int {
        switch self {
        case .classic:  return 5
        case .deepWork: return 10
        case .sprint:   return 3
        case .custom:   return 0
        }
    }

    var longBreakMinutes: Int {
        switch self {
        case .classic:  return 15
        case .deepWork: return 30
        case .sprint:   return 10
        case .custom:   return 0
        }
    }

    var description: String {
        switch self {
        case .classic:  return "25/5 · Classic Pomodoro"
        case .deepWork: return "50/10 · Sustained deep work"
        case .sprint:   return "15/3 · Quick bursts"
        case .custom:   return "Your own rhythm"
        }
    }

    var icon: String {
        switch self {
        case .classic:  return "timer"
        case .deepWork: return "brain"
        case .sprint:   return "bolt.fill"
        case .custom:   return "slider.horizontal.3"
        }
    }
}

// MARK: - Ambient Sound
enum AmbientSound: String, CaseIterable, Identifiable {
    case none    = "None"
    case library = "Library"
    case rain    = "Rain"
    case cafe    = "Café"
    case noise   = "White Noise"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .none:    return "speaker.slash"
        case .library: return "building.columns"
        case .rain:    return "cloud.rain"
        case .cafe:    return "cup.and.saucer.fill"
        case .noise:   return "waveform"
        }
    }

    var systemSoundID: UInt32? {
        // Fallback system sound IDs (no bundled audio files needed)
        switch self {
        case .none:    return nil
        case .library: return 1103
        case .rain:    return 1104
        case .cafe:    return 1105
        case .noise:   return 1106
        }
    }
}
