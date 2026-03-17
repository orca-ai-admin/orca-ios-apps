import SwiftUI
import StoreKit

// MARK: - Paywall — "Commit to Quitting"
struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var storeService: StoreService

    @State private var selectedPlan: String = "yearly"
    @State private var purchaseError: Error?
    @State private var showError = false
    @State private var appeared = false

    private var yearlyProduct: Product?  { storeService.products.first(where: { $0.id.contains("yearly") }) }
    private var monthlyProduct: Product? { storeService.products.first(where: { $0.id.contains("monthly") }) }

    private var yearlyDisplay: String  { yearlyProduct?.displayPrice  ?? "$24.99" }
    private var monthlyDisplay: String { monthlyProduct?.displayPrice ?? "$3.99" }

    private var yearlyPerMonth: String {
        guard let p = yearlyProduct else { return "≈ $2.08/mo" }
        let monthly = p.price / 12
        let fmt = NumberFormatter()
        fmt.numberStyle = .currency
        fmt.locale = Locale.current
        fmt.maximumFractionDigits = 2
        return "≈ \(fmt.string(from: monthly as NSDecimalNumber) ?? "$2.08")/mo"
    }

    // Milestones: first 3 free, rest blurred/locked
    private let milestones: [(icon: String, label: String, isLocked: Bool)] = [
        ("heart.fill",    "20 min — heart rate drops",       false),
        ("lungs.fill",    "8 hrs — carbon monoxide clears",   false),
        ("nose",          "48 hrs — taste & smell return",    false),
        ("figure.walk",   "2 weeks — circulation",            true),
        ("leaf.fill",     "1 month — lung function +30%",     true),
        ("trophy.fill",   "1 year — heart disease risk −50%", true),
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                DS.Colors.appBackground.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        heroSection
                            .padding(.bottom, DS.Space.lg)

                        VStack(spacing: DS.Space.lg) {
                            milestonesCard
                            pricingCards
                            ctaSection
                            legalFooter
                        }
                        .padding(.horizontal, DS.Space.md)
                        .padding(.bottom, DS.Space.xxl)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(DS.Colors.textMuted)
                            .font(.system(size: 22))
                    }
                }
            }
            .task { await storeService.loadProducts() }
            .alert("Purchase Failed", isPresented: $showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(purchaseError?.localizedDescription ?? "Something went wrong. Please try again.")
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Hero
    @ViewBuilder
    private var heroSection: some View {
        ZStack {
            LinearGradient(
                colors: [DS.Colors.cardElevated, DS.Colors.appBackground],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea(edges: .top)

            VStack(spacing: DS.Space.md) {
                Spacer(minLength: DS.Space.xxl)

                // Trophy
                ZStack {
                    Circle()
                        .fill(DS.Colors.goldGlow)
                        .frame(width: 90, height: 90)
                    Image(systemName: "trophy.fill")
                        .font(.system(size: 44))
                }

                VStack(spacing: DS.Space.xs) {
                    Text("Commit to Quitting")
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundStyle(DS.Colors.textPrimary)
                    Text("Unlock your full healing journey")
                        .font(DS.Fonts.body)
                        .foregroundStyle(DS.Colors.textSecondary)
                }
                .multilineTextAlignment(.center)

                Spacer(minLength: DS.Space.md)
            }
            .padding(.bottom, DS.Space.lg)
        }
        .frame(height: 280)
    }

    // MARK: - Milestones Card (locked ones blurred)
    @ViewBuilder
    private var milestonesCard: some View {
        VStack(alignment: .leading, spacing: DS.Space.sm) {
            Text("YOUR HEALING TIMELINE")
                .font(DS.Fonts.micro)
                .foregroundStyle(DS.Colors.gold)
                .kerning(2)
                .padding(.bottom, DS.Space.xs)

            ForEach(Array(milestones.enumerated()), id: \.offset) { _, item in
                HStack(spacing: DS.Space.sm) {
                    Image(systemName: item.icon)
                        .font(.system(size: 20))
                        .foregroundStyle(DS.Colors.gold)
                        .opacity(item.isLocked ? 0.3 : 1.0)
                    Text(item.label)
                        .font(DS.Fonts.subhead)
                        .foregroundStyle(item.isLocked ? DS.Colors.textMuted : DS.Colors.textSecondary)
                        .blur(radius: item.isLocked ? 5 : 0)
                    Spacer()
                    if item.isLocked {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 12))
                            .foregroundStyle(DS.Colors.gold)
                    } else {
                        Image(systemName: "checkmark.circle")
                            .font(.system(size: 14))
                            .foregroundStyle(DS.Colors.emerald)
                    }
                }
            }
        }
        .padding(DS.Space.md)
        .goldCard()
    }

    // MARK: - Pricing Cards
    @ViewBuilder
    private var pricingCards: some View {
        VStack(spacing: DS.Space.sm) {
            // Yearly
            Button {
                selectedPlan = "yearly"
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: DS.Space.sm) {
                            Text("Yearly")
                                .font(.system(size: 17, weight: .bold, design: .rounded))
                                .foregroundStyle(DS.Colors.textPrimary)
                            Text("BEST VALUE")
                                .font(.system(size: 9, weight: .heavy))
                                .foregroundStyle(DS.Colors.appBackground)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background(DS.Colors.gold)
                                .clipShape(Capsule())
                        }
                        Text(yearlyPerMonth)
                            .font(DS.Fonts.caption)
                            .foregroundStyle(DS.Colors.textMuted)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(yearlyDisplay)
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundStyle(DS.Colors.textPrimary)
                        Text("per year")
                            .font(DS.Fonts.caption)
                            .foregroundStyle(DS.Colors.textMuted)
                    }
                    Image(systemName: selectedPlan == "yearly" ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(selectedPlan == "yearly" ? DS.Colors.gold : DS.Colors.textMuted)
                        .font(.system(size: 20))
                        .padding(.leading, DS.Space.xs)
                }
                .padding(DS.Space.md)
                .background(DS.Colors.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.card))
                .overlay(
                    RoundedRectangle(cornerRadius: DS.Radius.card)
                        .strokeBorder(
                            selectedPlan == "yearly" ? DS.Colors.gold.opacity(0.7) : DS.Colors.goldBorder,
                            lineWidth: selectedPlan == "yearly" ? 1.5 : 0.75
                        )
                )
                .shadow(color: selectedPlan == "yearly" ? DS.Colors.goldGlow : .clear, radius: 10)
            }
            .buttonStyle(.plain)

            // Monthly
            Button {
                selectedPlan = "monthly"
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Monthly")
                            .font(.system(size: 17, weight: .semibold, design: .rounded))
                            .foregroundStyle(DS.Colors.textPrimary)
                        Text("Billed monthly, cancel anytime")
                            .font(DS.Fonts.caption)
                            .foregroundStyle(DS.Colors.textMuted)
                    }
                    Spacer()
                    Text(monthlyDisplay)
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                        .foregroundStyle(DS.Colors.textPrimary)
                    Image(systemName: selectedPlan == "monthly" ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(selectedPlan == "monthly" ? DS.Colors.gold : DS.Colors.textMuted)
                        .font(.system(size: 20))
                        .padding(.leading, DS.Space.xs)
                }
                .padding(DS.Space.md)
                .background(DS.Colors.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.card))
                .overlay(
                    RoundedRectangle(cornerRadius: DS.Radius.card)
                        .strokeBorder(
                            selectedPlan == "monthly" ? DS.Colors.gold.opacity(0.7) : DS.Colors.goldBorder,
                            lineWidth: selectedPlan == "monthly" ? 1.5 : 0.75
                        )
                )
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - CTA
    @ViewBuilder
    private var ctaSection: some View {
        VStack(spacing: DS.Space.sm) {
            Button(action: subscribe) {
                Text("Commit to Quitting")
            }
            .buttonStyle(GoldPrimaryButtonStyle())
            .shadow(color: DS.Colors.goldGlow, radius: 16)

            Button("Restore Purchases") {
                Task { await storeService.restorePurchases() }
            }
            .font(DS.Fonts.caption)
            .foregroundStyle(DS.Colors.textMuted)
        }
    }

    // MARK: - Legal
    @ViewBuilder
    private var legalFooter: some View {
        VStack(spacing: DS.Space.sm) {
            HStack(spacing: DS.Space.lg) {
                Link("Privacy Policy", destination: URL(string: "https://orca-ai-admin.github.io/app-legal/nicofree/privacy")!)
                    .font(DS.Fonts.micro)
                    .foregroundStyle(DS.Colors.textMuted)
                Link("Terms of Use", destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
                    .font(DS.Fonts.micro)
                    .foregroundStyle(DS.Colors.textMuted)
            }
            Text("Subscription auto-renews unless cancelled at least 24 hours before the current period ends. Manage in App Store settings.")
                .font(DS.Fonts.micro)
                .foregroundStyle(DS.Colors.textMuted)
                .multilineTextAlignment(.center)
        }
    }

    private func subscribe() {
        let product = selectedPlan == "yearly" ? yearlyProduct : monthlyProduct
        guard let product else { return }
        Task {
            do {
                try await storeService.purchase(product)
                if storeService.isPro { dismiss() }
            } catch {
                purchaseError = error
                showError = true
            }
        }
    }
}
