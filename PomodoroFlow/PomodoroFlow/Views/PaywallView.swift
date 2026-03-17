// PaywallView.swift — PomodoroFlow
// "Master Your Focus" — Zen paywall with Pro feature hero
import SwiftUI
import StoreKit

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var storeKit = StoreKitManager.shared
    @State private var selectedID  = "com.orcaai.pomodoroflow.yearly"
    @State private var isPurchasing = false

    var onDismiss: (() -> Void)?

    private var yearlyProduct:  Product? { storeKit.yearlyProduct() }
    private var monthlyProduct: Product? { storeKit.monthlyProduct() }

    private var yearlyPrice:  String { yearlyProduct?.displayPrice  ?? "$19.99" }
    private var monthlyPrice: String { monthlyProduct?.displayPrice ?? "$2.99" }

    private var yearlyMonthly: String {
        guard let p = yearlyProduct else { return "≈ $1.67/mo" }
        let m = p.price / 12
        let fmt = NumberFormatter()
        fmt.numberStyle = .currency
        fmt.locale = Locale.current
        return "≈ \(fmt.string(from: m as NSDecimalNumber) ?? "$1.67")/mo"
    }

    private let proFeatures: [(icon: String, title: String, subtitle: String)] = [
        ("chart.xyaxis.line",       "Weekly heat map",       "See your peak focus windows"),
        ("slider.horizontal.3",     "Custom timers",         "Deep Work 50/10, Sprint 15/3"),
        ("speaker.wave.2",          "Ambient sounds",        "Library, rain, café, white noise"),
        ("tag",                     "Task tracking",         "See time per project"),
        ("square.and.arrow.up",     "Export data",           "CSV or JSON export"),
        ("clock.badge.checkmark",   "Full session history",  "Unlimited log access"),
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                DS.Colors.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        heroSection
                        VStack(spacing: DS.Spacing.md) {
                            featuresSection
                            pricingCards
                            ctaSection
                            footerText
                        }
                        .padding(.horizontal, DS.Spacing.lg)
                        .padding(.top, DS.Spacing.lg)
                        .padding(.bottom, DS.Spacing.xxl)
                    }
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(DS.Colors.background, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                        onDismiss?()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .light))
                            .foregroundStyle(DS.Colors.textSecondary)
                            .padding(8)
                            .background(DS.Colors.cardBg)
                            .clipShape(Circle())
                    }
                }
            }
            .preferredColorScheme(.dark)
        }
    }

    // MARK: - Hero

    private var heroSection: some View {
        ZStack {
            DS.Colors.cardBg

            VStack(spacing: DS.Spacing.lg) {
                // Glowing timer illustration
                ZStack {
                    Circle()
                        .fill(DS.Colors.focus.opacity(0.06))
                        .frame(width: 180, height: 180)
                    Circle()
                        .trim(from: 0, to: 0.78)
                        .stroke(DS.Colors.focus, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                        .frame(width: 130, height: 130)
                        .rotationEffect(.degrees(-90))
                        .softGlow(DS.Colors.focus, intensity: 1.0)
                    VStack(spacing: 2) {
                        Text("36:00")
                            .font(DS.Typography.timerMedium)
                            .foregroundStyle(DS.Colors.focus)
                            .softGlow(DS.Colors.focus, intensity: 0.6)
                        Text("Deep Work")
                            .font(DS.Typography.caption2)
                            .foregroundStyle(DS.Colors.textTertiary)
                    }
                }

                VStack(spacing: DS.Spacing.xs) {
                    Text("Master Your Focus")
                        .font(.system(size: 28, weight: .light))
                        .foregroundStyle(DS.Colors.textPrimary)
                    Text("Unlock analytics, ambient sounds,\ncustom timers and more.")
                        .font(DS.Typography.subheadline)
                        .foregroundStyle(DS.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                }
            }
            .padding(.vertical, DS.Spacing.xl)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Features

    private var featuresSection: some View {
        VStack(spacing: 0) {
            ForEach(proFeatures.indices, id: \.self) { i in
                let f = proFeatures[i]
                HStack(spacing: DS.Spacing.md) {
                    Image(systemName: f.icon)
                        .font(.system(size: 18, weight: .light))
                        .foregroundStyle(DS.Colors.focus)
                        .frame(width: 28)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(f.title)
                            .font(DS.Typography.subheadline)
                            .foregroundStyle(DS.Colors.textPrimary)
                        Text(f.subtitle)
                            .font(DS.Typography.caption)
                            .foregroundStyle(DS.Colors.textSecondary)
                    }
                    Spacer()
                }
                .padding(.vertical, DS.Spacing.sm)

                if i < proFeatures.count - 1 {
                    Divider()
                        .background(DS.Colors.cardBorder)
                }
            }
        }
        .zenCard()
    }

    // MARK: - Pricing Cards

    private var pricingCards: some View {
        VStack(spacing: DS.Spacing.sm) {
            // Yearly
            Button { selectedID = "com.orcaai.pomodoroflow.yearly" } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: DS.Spacing.xs) {
                            Text("Yearly")
                                .font(DS.Typography.headline)
                                .foregroundStyle(DS.Colors.textPrimary)
                            Text("BEST VALUE")
                                .font(.system(size: 9, weight: .semibold))
                                .foregroundStyle(DS.Colors.background)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background(DS.Colors.focus)
                                .cornerRadius(DS.Radius.pill)
                        }
                        Text(yearlyMonthly)
                            .font(DS.Typography.caption)
                            .foregroundStyle(DS.Colors.textSecondary)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(yearlyPrice)
                            .font(DS.Typography.headline)
                            .foregroundStyle(DS.Colors.textPrimary)
                            .monospacedDigit()
                        Text("per year")
                            .font(DS.Typography.caption2)
                            .foregroundStyle(DS.Colors.textSecondary)
                    }
                    selectionCircle(selected: selectedID.contains("yearly"))
                }
                .padding(DS.Spacing.md)
                .background(
                    selectedID.contains("yearly")
                        ? DS.Colors.focus.opacity(0.08)
                        : DS.Colors.cardBg
                )
                .cornerRadius(DS.Radius.lg)
                .overlay(
                    RoundedRectangle(cornerRadius: DS.Radius.lg)
                        .stroke(
                            selectedID.contains("yearly")
                                ? DS.Colors.focus.opacity(0.5)
                                : DS.Colors.cardBorder,
                            lineWidth: 1.5
                        )
                )
            }
            .buttonStyle(.plain)

            // Monthly
            Button { selectedID = "com.orcaai.pomodoroflow.monthly" } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Monthly")
                            .font(DS.Typography.headline)
                            .foregroundStyle(DS.Colors.textPrimary)
                        Text("Billed monthly")
                            .font(DS.Typography.caption)
                            .foregroundStyle(DS.Colors.textSecondary)
                    }
                    Spacer()
                    Text(monthlyPrice)
                        .font(DS.Typography.headline)
                        .foregroundStyle(DS.Colors.textPrimary)
                        .monospacedDigit()
                    selectionCircle(selected: selectedID.contains("monthly"))
                }
                .padding(DS.Spacing.md)
                .background(DS.Colors.cardBg)
                .cornerRadius(DS.Radius.lg)
                .overlay(
                    RoundedRectangle(cornerRadius: DS.Radius.lg)
                        .stroke(
                            selectedID.contains("monthly")
                                ? DS.Colors.focus.opacity(0.5)
                                : DS.Colors.cardBorder,
                            lineWidth: 1
                        )
                )
            }
            .buttonStyle(.plain)
        }
    }

    private func selectionCircle(selected: Bool) -> some View {
        Image(systemName: selected ? "checkmark.circle.fill" : "circle")
            .foregroundStyle(selected ? DS.Colors.focus : DS.Colors.textTertiary)
            .font(.system(size: 20))
            .padding(.leading, DS.Spacing.xs)
    }

    // MARK: - CTA

    private var ctaSection: some View {
        VStack(spacing: DS.Spacing.sm) {
            Button(action: purchase) {
                Group {
                    if isPurchasing {
                        ProgressView()
                            .tint(DS.Colors.background)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                    } else {
                        Text("Continue")
                            .font(DS.Typography.headline)
                            .foregroundStyle(DS.Colors.background)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                    }
                }
            }
            .background(DS.Colors.focus)
            .cornerRadius(DS.Radius.lg)
            .softGlow(DS.Colors.focus, intensity: 0.4)
            .disabled(isPurchasing || storeKit.products.isEmpty)
            .buttonStyle(ZenButtonStyle())

            Button("Restore purchases") {
                Task {
                    await storeKit.restorePurchases()
                    if storeKit.isPremium { dismiss(); onDismiss?() }
                }
            }
            .font(DS.Typography.footnote)
            .foregroundStyle(DS.Colors.textTertiary)
        }
    }

    private var footerText: some View {
        VStack(spacing: DS.Spacing.xs) {
            Text("Subscription auto-renews. Cancel anytime in App Store settings.")
            if let url = URL(string: "https://orca-ai-admin.github.io/app-legal/pomodoroflow/privacy") {
                Link("Privacy Policy", destination: url)
                    .foregroundStyle(DS.Colors.textTertiary)
            }
        }
        .font(DS.Typography.caption2)
        .foregroundStyle(DS.Colors.textTertiary)
        .multilineTextAlignment(.center)
    }

    // MARK: - Purchase

    private func purchase() {
        let product = selectedID.contains("yearly") ? yearlyProduct : monthlyProduct
        guard let product else { return }
        isPurchasing = true
        Task {
            let ok = await storeKit.purchase(product)
            isPurchasing = false
            if ok { dismiss(); onDismiss?() }
        }
    }
}
