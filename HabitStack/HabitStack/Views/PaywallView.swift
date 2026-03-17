import SwiftUI
import SwiftData
import StoreKit

// MARK: - Paywall View
// "Build Better Habits" — hero: beautiful filled contribution graph

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: StoreKitService
    @State private var selectedPlan: PlanType = .yearly
    @State private var isPurchasing = false
    @State private var errorMessage: String?

    enum PlanType { case yearly, monthly }

    // Fake filled contribution graph for the hero
    private var demoIntensities: [Double] {
        let weeks = 15
        let days  = 7
        return (0..<(weeks * days)).map { i in
            let w = i / days
            let d = i % days
            // Build up from empty to filled (newer weeks = more complete)
            let base = Double(w) / Double(weeks - 1)
            let noise = Double.random(in: -0.15...0.15)
            // weekends slightly less
            let dayFactor: Double = (d == 0 || d == 6) ? 0.7 : 1.0
            return min(1, max(0, (base + noise) * dayFactor))
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                DS.Colors.background.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: DS.Spacing.lg) {
                        // ── Hero ─────────────────────────────────────
                        heroSection

                        // ── Features ─────────────────────────────────
                        featuresSection

                        // ── Plan selector ────────────────────────────
                        planSelector

                        // ── CTA ───────────────────────────────────────
                        ctaSection

                        // Footer
                        footerLinks
                    }
                    .padding(.bottom, DS.Spacing.xxl)
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(DS.Colors.textMuted)
                    }
                }
            }
        }
    }

    // MARK: - Hero
    private var heroSection: some View {
        VStack(spacing: DS.Spacing.md) {
            // Logo
            HStack(spacing: DS.Spacing.sm) {
                Image(systemName: "bolt.circle.fill")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(DS.Colors.accent)
                Text("HabitStack Pro")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(DS.Colors.textPrimary)
            }
            .padding(.top, DS.Spacing.lg)

            Text("Build Better Habits")
                .font(.system(size: 17))
                .foregroundStyle(DS.Colors.textSecondary)

            // Demo contribution graph (beautiful and filled)
            VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                Text("Your year in habits")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(DS.Colors.textMuted)

                MiniContributionGraph(intensities: demoIntensities)
                    .padding(.vertical, DS.Spacing.sm)
            }
            .padding(DS.Spacing.md)
            .background(DS.Colors.surface)
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.lg))
            .overlay(
                RoundedRectangle(cornerRadius: DS.Radius.lg)
                    .stroke(
                        LinearGradient(
                            colors: [DS.Colors.accent.opacity(0.5), DS.Colors.success.opacity(0.5)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.5
                    )
            )
            .padding(.horizontal, DS.Spacing.md)
        }
    }

    // MARK: - Features
    private var featuresSection: some View {
        VStack(spacing: DS.Spacing.sm) {
            FeatureRow(icon: "infinity", color: DS.Colors.accent,
                       title: "Unlimited habits",
                       subtitle: "Track everything — no 5-habit cap")
            FeatureRow(icon: "link.circle.fill", color: DS.Colors.success,
                       title: "Unlimited habit stacks",
                       subtitle: "Chain as many habits as you want")
            FeatureRow(icon: "chart.line.uptrend.xyaxis", color: DS.Colors.warning,
                       title: "Deep insights",
                       subtitle: "Weekly stats, streaks, and patterns")
            FeatureRow(icon: "bell.fill", color: DS.Colors.accent,
                       title: "Smart reminders",
                       subtitle: "Per-habit reminders at your time")
            FeatureRow(icon: "square.grid.2x2", color: DS.Colors.success,
                       title: "Home screen widget",
                       subtitle: "Your habits at a glance")
        }
        .padding(.horizontal, DS.Spacing.md)
    }

    // MARK: - Plan Selector
    private var planSelector: some View {
        VStack(spacing: DS.Spacing.sm) {
            PlanButton(
                isSelected: selectedPlan == .yearly,
                title: "Yearly",
                price: store.yearlyPriceString,
                badge: "Best Value — 48% off",
                badgeColor: DS.Colors.success
            ) {
                selectedPlan = .yearly
            }

            PlanButton(
                isSelected: selectedPlan == .monthly,
                title: "Monthly",
                price: store.monthlyPriceString,
                badge: nil,
                badgeColor: .clear
            ) {
                selectedPlan = .monthly
            }
        }
        .padding(.horizontal, DS.Spacing.md)
    }

    // MARK: - CTA
    private var ctaSection: some View {
        VStack(spacing: DS.Spacing.sm) {
            if let error = errorMessage {
                Text(error)
                    .font(.system(size: 13))
                    .foregroundStyle(DS.Colors.danger)
                    .multilineTextAlignment(.center)
            }

            Button {
                Task { await purchase() }
            } label: {
                ZStack {
                    if isPurchasing {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text(store.isPro ? "Already Pro ✓" : "Start Free Trial")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    LinearGradient(
                        colors: [DS.Colors.accent, DS.Colors.accentMuted],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.xl))
            }
            .disabled(isPurchasing || store.isPro)
            .padding(.horizontal, DS.Spacing.md)

            Text("Cancel anytime · No commitment")
                .font(.system(size: 12))
                .foregroundStyle(DS.Colors.textMuted)
        }
    }

    // MARK: - Footer
    private var footerLinks: some View {
        HStack(spacing: DS.Spacing.lg) {
            Button("Restore Purchases") {
                Task { await store.restore() }
            }
            .font(.system(size: 12))
            .foregroundStyle(DS.Colors.textMuted)

            Link("Privacy Policy",
                 destination: URL(string: "https://orca-ai-admin.github.io/app-legal/habitstack/privacy")!)
                .font(.system(size: 12))
                .foregroundStyle(DS.Colors.textMuted)

            Link("Terms of Use",
                 destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
                .font(.system(size: 12))
                .foregroundStyle(DS.Colors.textMuted)
        }
        .padding(.horizontal, DS.Spacing.md)
    }

    // MARK: - Purchase
    private func purchase() async {
        guard !store.isPro else { return }
        isPurchasing = true
        errorMessage = nil
        defer { isPurchasing = false }

        let product: Product? = selectedPlan == .yearly
            ? await { await store.yearlyProduct }()
            : await { await store.monthlyProduct }()

        guard let p = product else {
            errorMessage = "Product unavailable. Please try again."
            return
        }

        do {
            try await store.purchase(p)
            if store.isPro { dismiss() }
        } catch {
            errorMessage = "Purchase failed: \(error.localizedDescription)"
        }
    }
}

// MARK: - Supporting Views

struct FeatureRow: View {
    let icon: String
    let color: Color
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: DS.Spacing.md) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 40, height: 40)
                Image(systemName: icon)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(color)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(DS.Colors.textPrimary)
                Text(subtitle)
                    .font(.system(size: 13))
                    .foregroundStyle(DS.Colors.textSecondary)
            }
            Spacer()
        }
        .padding(DS.Spacing.sm + 4)
        .background(DS.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.md))
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.md)
                .stroke(DS.Colors.border, lineWidth: 1)
        )
    }
}

struct PlanButton: View {
    let isSelected: Bool
    let title: String
    let price: String
    let badge: String?
    let badgeColor: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: DS.Spacing.sm) {
                        Text(title)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(DS.Colors.textPrimary)
                        if let badge = badge {
                            Text(badge)
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(badgeColor)
                                .clipShape(Capsule())
                        }
                    }
                }
                Spacer()
                Text(price)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(DS.Colors.textPrimary)

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundStyle(isSelected ? DS.Colors.accent : DS.Colors.border)
                    .padding(.leading, 4)
            }
            .padding(DS.Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: DS.Radius.md)
                    .fill(DS.Colors.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: DS.Radius.md)
                    .stroke(isSelected ? DS.Colors.accent : DS.Colors.border,
                            lineWidth: isSelected ? 2 : 1)
            )
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.3), value: isSelected)
    }
}
