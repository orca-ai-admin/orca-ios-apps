import SwiftUI

// MARK: - Milestone celebration sheet
struct MilestoneView: View {
    let milestone: HealthMilestone
    @Environment(\.dismiss) private var dismiss

    @State private var appeared = false
    @State private var pulse = false

    var body: some View {
        ZStack {
            DS.Colors.appBackground.ignoresSafeArea()

            VStack(spacing: DS.Space.xl) {
                Spacer()

                // Pulsing icon
                ZStack {
                    Circle()
                        .fill(DS.Colors.goldGlow)
                        .frame(width: 140, height: 140)
                        .scaleEffect(pulse ? 1.12 : 1.0)
                        .animation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true), value: pulse)
                    Circle()
                        .strokeBorder(DS.Colors.gold.opacity(0.4), lineWidth: 2)
                        .frame(width: 140, height: 140)
                    Image(systemName: milestone.icon)
                        .font(.system(size: 52))
                        .foregroundStyle(DS.Colors.gold)
                }
                .opacity(appeared ? 1 : 0)
                .scaleEffect(appeared ? 1 : 0.3)

                VStack(spacing: DS.Space.sm) {
                    Text("MILESTONE UNLOCKED")
                        .font(DS.Fonts.micro)
                        .foregroundStyle(DS.Colors.gold)
                        .kerning(3)

                    Text(milestone.title)
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundStyle(DS.Colors.textPrimary)
                        .multilineTextAlignment(.center)

                    Text(milestone.description)
                        .font(DS.Fonts.body)
                        .foregroundStyle(DS.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                        .padding(.horizontal, DS.Space.lg)
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 20)

                // Time badge
                VStack(spacing: DS.Space.xs) {
                    Text(timeLabel)
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(DS.Colors.gold)
                    Text("without cigarettes")
                        .font(DS.Fonts.caption)
                        .foregroundStyle(DS.Colors.textMuted)
                }
                .padding(.horizontal, DS.Space.xl)
                .padding(.vertical, DS.Space.md)
                .goldCard(glowing: true)
                .padding(.horizontal, DS.Space.xl)
                .opacity(appeared ? 1 : 0)

                Spacer()

                Button("Keep Going →") { dismiss() }
                    .buttonStyle(GoldPrimaryButtonStyle())
                    .padding(.horizontal, DS.Space.md)
                    .shadow(color: DS.Colors.goldGlow, radius: 16)
                    .opacity(appeared ? 1 : 0)
                    .padding(.bottom, DS.Space.xxl)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.65).delay(0.1)) {
                appeared = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                pulse = true
            }
        }
    }

    private var timeLabel: String {
        let t = milestone.timeInterval
        let days  = Int(t / 86400)
        let hours = Int(t / 3600)
        let mins  = Int(t / 60)
        let years = days / 365
        if years >= 1  { return years == 1 ? "1 year" : "\(years) years" }
        if days >= 1   { return days == 1 ? "1 day" : "\(days) days" }
        if hours >= 1  { return hours == 1 ? "1 hour" : "\(hours) hours" }
        return "\(mins) minutes"
    }
}
