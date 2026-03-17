import SwiftUI

// MARK: - Onboarding — 3 screens
// 1. "Build systems, not goals"
// 2. "Start with your morning"
// 3. "Watch your progress grow"

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var currentPage = 0

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            id: 0,
            icon: "bolt.circle.fill",
            iconColor: DS.Colors.accent,
            title: "Build systems,\nnot goals",
            subtitle: "Goals are about results. Systems are about the process. HabitStack is your daily operating system for self-improvement.",
            badge: nil
        ),
        OnboardingPage(
            id: 1,
            icon: "link.circle.fill",
            iconColor: DS.Colors.success,
            title: "Start with\nyour morning",
            subtitle: "Chain habits together. Wake up → make bed → hydrate → stretch. One stack, one flow. James Clear calls it habit stacking.",
            badge: "Habit Stacking"
        ),
        OnboardingPage(
            id: 2,
            icon: "chart.bar.fill",
            iconColor: DS.Colors.warning,
            title: "Watch your\nprogress grow",
            subtitle: "Your contribution graph fills up over time — like GitHub, but for life. Every green square is a win. Keep it green.",
            badge: nil
        ),
    ]

    var body: some View {
        ZStack {
            DS.Colors.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // Pages
                TabView(selection: $currentPage) {
                    ForEach(pages) { page in
                        OnboardingPageView(page: page, isLast: page.id == pages.count - 1) {
                            if page.id == pages.count - 1 {
                                completeOnboarding()
                            } else {
                                withAnimation { currentPage = page.id + 1 }
                            }
                        }
                        .tag(page.id)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                // Dots + button
                VStack(spacing: DS.Spacing.lg) {
                    // Progress dots
                    HStack(spacing: DS.Spacing.sm) {
                        ForEach(0..<pages.count, id: \.self) { i in
                            Capsule()
                                .fill(i == currentPage ? DS.Colors.accent : DS.Colors.border)
                                .frame(width: i == currentPage ? 20 : 8, height: 8)
                                .animation(.spring(response: 0.3), value: currentPage)
                        }
                    }

                    // CTA button
                    Button {
                        if currentPage < pages.count - 1 {
                            withAnimation { currentPage += 1 }
                        } else {
                            completeOnboarding()
                        }
                    } label: {
                        Text(currentPage < pages.count - 1 ? "Continue" : "Get Started")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(DS.Colors.accent)
                            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.xl))
                            .padding(.horizontal, DS.Spacing.lg)
                    }

                    if currentPage < pages.count - 1 {
                        Button("Skip") {
                            completeOnboarding()
                        }
                        .font(.system(size: 14))
                        .foregroundStyle(DS.Colors.textMuted)
                    }
                }
                .padding(.bottom, DS.Spacing.xxl)
            }
        }
    }

    private func completeOnboarding() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            hasCompletedOnboarding = true
        }
    }
}

// MARK: - Onboarding Page Model
struct OnboardingPage: Identifiable {
    let id: Int
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String
    let badge: String?
}

// MARK: - Onboarding Page View
struct OnboardingPageView: View {
    let page: OnboardingPage
    let isLast: Bool
    let onContinue: () -> Void

    var body: some View {
        VStack(spacing: DS.Spacing.xl) {
            Spacer()

            // Icon hero
            ZStack {
                Circle()
                    .fill(page.iconColor.opacity(0.1))
                    .frame(width: 120, height: 120)
                Circle()
                    .fill(page.iconColor.opacity(0.2))
                    .frame(width: 90, height: 90)
                Image(systemName: page.icon)
                    .font(.system(size: 48, weight: .semibold))
                    .foregroundStyle(page.iconColor)
            }

            VStack(spacing: DS.Spacing.md) {
                // Badge
                if let badge = page.badge {
                    Text(badge)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(page.iconColor)
                        .padding(.horizontal, DS.Spacing.md)
                        .padding(.vertical, 5)
                        .background(
                            Capsule().fill(page.iconColor.opacity(0.15))
                        )
                }

                Text(page.title)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundStyle(DS.Colors.textPrimary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)

                Text(page.subtitle)
                    .font(.system(size: 16))
                    .foregroundStyle(DS.Colors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, DS.Spacing.lg)
                    .lineSpacing(3)
            }

            // Page-specific illustration
            if page.id == 1 {
                morningStackIllustration
            } else if page.id == 2 {
                miniGraphIllustration
            }

            Spacer()
            Spacer()
        }
        .padding(.horizontal, DS.Spacing.md)
    }

    // Morning stack: wake → bed → hydrate → stretch
    private var morningStackIllustration: some View {
        HStack(spacing: DS.Spacing.xs) {
            ForEach([
                ("bed.double.fill", "Wake"),
                ("house.fill", "Make Bed"),
                ("drop.fill", "Hydrate"),
                ("figure.yoga", "Stretch"),
            ], id: \.0) { (icon, label) in
                HStack(spacing: DS.Spacing.xs) {
                    VStack(spacing: 4) {
                        ZStack {
                            Circle()
                                .fill(DS.Colors.success.opacity(0.15))
                                .frame(width: 44, height: 44)
                            Image(systemName: icon)
                                .font(.system(size: 18))
                                .foregroundStyle(DS.Colors.success)
                        }
                        Text(label)
                            .font(.system(size: 9, weight: .medium))
                            .foregroundStyle(DS.Colors.textMuted)
                    }
                    if label != "Stretch" {
                        Image(systemName: "arrow.right")
                            .font(.system(size: 10))
                            .foregroundStyle(DS.Colors.textMuted)
                            .padding(.bottom, 12)
                    }
                }
            }
        }
        .padding(DS.Spacing.md)
        .background(DS.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.lg))
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.lg)
                .stroke(DS.Colors.border, lineWidth: 1)
        )
    }

    // Mini filled contribution graph
    private var miniGraphIllustration: some View {
        let intensities: [Double] = (0..<(15 * 7)).map { i in
            let w = Double(i / 7)
            return min(1.0, (w / 14.0) * 1.2)
        }

        return VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            Text("Your progress over time")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(DS.Colors.textMuted)

            MiniContributionGraph(intensities: intensities)
        }
        .padding(DS.Spacing.md)
        .background(DS.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.lg))
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.lg)
                .stroke(DS.Colors.border, lineWidth: 1)
        )
    }
}
