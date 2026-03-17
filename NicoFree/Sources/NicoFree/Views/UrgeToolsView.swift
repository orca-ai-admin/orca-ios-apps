import SwiftUI

// MARK: - Urge Surfing & Craving Tools
struct UrgeToolsView: View {
    @State private var selectedTool: UrgeTool?
    @State private var breathPhase: BreathPhase = .inhale
    @State private var breathTimer: Timer?
    @State private var breathSeconds = 0
    @State private var isBreathing = false

    enum UrgeTool: String, CaseIterable, Identifiable {
        case breathing = "Box Breathing"
        case grounding = "5-4-3-2-1 Grounding"
        case facts     = "Quick Facts"
        var id: String { rawValue }
    }

    enum BreathPhase {
        case inhale, hold1, exhale, hold2
        var label: String {
            switch self {
            case .inhale: return "Breathe In"
            case .hold1:  return "Hold"
            case .exhale: return "Breathe Out"
            case .hold2:  return "Hold"
            }
        }
        var duration: Int {
            switch self { case .inhale: return 4; case .hold1: return 4; case .exhale: return 4; case .hold2: return 4 }
        }
        var color: Color {
            switch self {
            case .inhale: return DS.Colors.emerald
            case .hold1:  return DS.Colors.gold
            case .exhale: return DS.Colors.emerald.opacity(0.7)
            case .hold2:  return DS.Colors.gold.opacity(0.7)
            }
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                DS.Colors.appBackground.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: DS.Space.md) {
                        headerCard

                        ForEach(UrgeTool.allCases) { tool in
                            toolButton(tool)
                        }

                        if let tool = selectedTool {
                            toolContent(tool)
                                .transition(.opacity.combined(with: .move(edge: .bottom)))
                        }

                        Spacer(minLength: DS.Space.xxl)
                    }
                    .padding(.horizontal, DS.Space.md)
                    .padding(.top, DS.Space.md)
                }
            }
            .navigationTitle("Craving Tools")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private var headerCard: some View {
        HStack(spacing: DS.Space.sm) {
            Image(systemName: "timer")
                .font(.system(size: 20))
                .foregroundStyle(DS.Colors.gold)
            Text("A craving typically passes in 3–5 minutes.\nThese tools help you ride it out.")
                .font(DS.Fonts.caption)
                .foregroundStyle(DS.Colors.textSecondary)
                .lineSpacing(3)
        }
        .padding(DS.Space.md)
        .goldCard()
    }

    @ViewBuilder
    private func toolButton(_ tool: UrgeTool) -> some View {
        Button {
            withAnimation(.spring(duration: 0.35)) {
                if selectedTool == tool { selectedTool = nil }
                else { selectedTool = tool }
            }
        } label: {
            HStack {
                Image(systemName: toolIcon(tool))
                    .font(.system(size: 18))
                    .foregroundStyle(DS.Colors.gold)
                    .frame(width: 28)
                Text(tool.rawValue)
                    .font(DS.Fonts.subhead)
                    .foregroundStyle(DS.Colors.textPrimary)
                Spacer()
                Image(systemName: selectedTool == tool ? "chevron.up" : "chevron.down")
                    .font(.system(size: 13))
                    .foregroundStyle(DS.Colors.textMuted)
            }
            .padding(DS.Space.md)
            .goldCard(glowing: selectedTool == tool)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func toolContent(_ tool: UrgeTool) -> some View {
        switch tool {
        case .breathing:  breathingTool
        case .grounding:  groundingTool
        case .facts:      factsCard
        }
    }

    // MARK: - Box Breathing
    @ViewBuilder
    private var breathingTool: some View {
        VStack(spacing: DS.Space.lg) {
            ZStack {
                Circle()
                    .strokeBorder(breathPhase.color.opacity(0.25), lineWidth: 2)
                    .frame(width: 160, height: 160)
                Circle()
                    .fill(breathPhase.color.opacity(0.12))
                    .frame(width: isBreathing ? 160 : 80, height: isBreathing ? 160 : 80)
                    .animation(.easeInOut(duration: Double(breathPhase.duration)), value: breathPhase)

                VStack(spacing: DS.Space.xs) {
                    Text(breathPhase.label)
                        .font(DS.Fonts.subhead)
                        .foregroundStyle(breathPhase.color)
                    Text("\(breathSeconds)")
                        .font(.system(size: 36, weight: .thin, design: .rounded))
                        .foregroundStyle(DS.Colors.textPrimary)
                        .monospacedDigit()
                }
            }

            if isBreathing {
                Button("Stop", action: stopBreathing)
                    .buttonStyle(GoldSecondaryButtonStyle())
            } else {
                Button("Start Box Breathing", action: startBreathing)
                    .buttonStyle(GoldPrimaryButtonStyle())
            }
        }
        .padding(DS.Space.md)
        .goldCard()
    }

    // MARK: - 5-4-3-2-1 Grounding
    @ViewBuilder
    private var groundingTool: some View {
        VStack(alignment: .leading, spacing: DS.Space.sm) {
            Text("5-4-3-2-1 Grounding Technique")
                .font(DS.Fonts.subhead)
                .foregroundStyle(DS.Colors.textPrimary)

            ForEach(groundingSteps, id: \.number) { step in
                HStack(alignment: .top, spacing: DS.Space.sm) {
                    Text("\(step.number)")
                        .font(.system(size: 24, weight: .thin, design: .rounded))
                        .foregroundStyle(DS.Colors.gold)
                        .frame(width: 28, alignment: .leading)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(step.sense)
                            .font(DS.Fonts.subhead)
                            .foregroundStyle(DS.Colors.textSecondary)
                        Text(step.instruction)
                            .font(DS.Fonts.caption)
                            .foregroundStyle(DS.Colors.textMuted)
                            .lineSpacing(2)
                    }
                }
            }
        }
        .padding(DS.Space.md)
        .goldCard()
    }

    // MARK: - Quick Facts
    @ViewBuilder
    private var factsCard: some View {
        VStack(alignment: .leading, spacing: DS.Space.sm) {
            Text("Remember These")
                .font(DS.Fonts.subhead)
                .foregroundStyle(DS.Colors.textPrimary)
            ForEach(urgeFacts, id: \.self) { fact in
                HStack(alignment: .top, spacing: DS.Space.sm) {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 12))
                        .foregroundStyle(DS.Colors.gold)
                        .padding(.top, 2)
                    Text(fact)
                        .font(DS.Fonts.caption)
                        .foregroundStyle(DS.Colors.textSecondary)
                        .lineSpacing(2)
                }
            }
        }
        .padding(DS.Space.md)
        .goldCard()
    }

    // MARK: - Breathing Logic
    private func startBreathing() {
        isBreathing = true
        breathPhase = .inhale
        breathSeconds = breathPhase.duration
        breathTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            breathSeconds -= 1
            if breathSeconds <= 0 {
                advanceBreath()
            }
        }
    }

    private func stopBreathing() {
        isBreathing = false
        breathTimer?.invalidate()
        breathTimer = nil
        breathPhase = .inhale
        breathSeconds = 0
    }

    private func advanceBreath() {
        switch breathPhase {
        case .inhale: breathPhase = .hold1
        case .hold1:  breathPhase = .exhale
        case .exhale: breathPhase = .hold2
        case .hold2:  breathPhase = .inhale
        }
        breathSeconds = breathPhase.duration
    }

    private func toolIcon(_ tool: UrgeTool) -> String {
        switch tool {
        case .breathing: return "wind"
        case .grounding: return "hand.raised.fill"
        case .facts:     return "bolt.fill"
        }
    }

    private let groundingSteps: [(number: Int, sense: String, instruction: String)] = [
        (5, "See", "Name 5 things you can see right now."),
        (4, "Touch", "Name 4 things you can physically feel."),
        (3, "Hear", "Name 3 things you can hear."),
        (2, "Smell", "Name 2 things you can smell."),
        (1, "Taste", "Name 1 thing you can taste."),
    ]

    private let urgeFacts = [
        "Nicotine addiction is psychological. The urge you feel is a brain signal, not a physical need.",
        "After 72 hours, nicotine is gone from your body. What remains is habit.",
        "Each craving you don't act on weakens the neural pathway that caused it.",
        "The average craving peaks at 3 minutes and fades completely by 5 minutes.",
        "You have outlasted every craving you've ever had. You will outlast this one too.",
    ]
}
