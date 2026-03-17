import SwiftUI
import StoreKit

struct PaywallView: View {
    @Environment(StoreViewModel.self) private var storeVM
    @Environment(\.dismiss)           private var dismiss
    @State private var selectedPlan: String = "yearly"
    @State private var isPurchasing = false

    // Price helpers
    private var yearlyPrice:  String { storeVM.yearlyProduct?.displayPrice  ?? "$19.99" }
    private var monthlyPrice: String { storeVM.monthlyProduct?.displayPrice ?? "$2.99" }
    private var yearlyMonthly: String {
        guard let p = storeVM.yearlyProduct else { return "≈ $1.67/mo" }
        let m = p.price / 12
        let f = NumberFormatter(); f.numberStyle = .currency; f.locale = p.priceFormatStyle.locale
        return "≈ \(f.string(from: m as NSDecimalNumber) ?? "$1.67")/mo"
    }

    // Garden preview tiles
    private let tiles: [(Color, Int)] = [
        (.yellow, 0), (.pink, 1), (.green, 2), (.yellow, 3), (.pink, 4),
        (.green, 5), (.yellow, 6), (.pink, 7), (.green, 8), (.yellow, 9),
        (.pink, 10), (.green, 11), (.yellow, 12), (.pink, 13), (.green, 14),
        (.yellow, 15), (.pink, 16), (.green, 17), (.yellow, 18)
    ]

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    gardenHero
                    VStack(spacing: DS.Space.lg) {
                        featureComparison
                        pricingCards
                        ctaSection
                        legalFooter
                    }
                    .padding(.top, DS.Space.lg)
                    .padding(.horizontal, DS.Space.lg)
                    .padding(.bottom, DS.Space.xxl)
                }
            }
            .ignoresSafeArea(edges: .top)
            .background(DS.Colors.background)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(DS.Colors.cream.opacity(0.6))
                            .font(.title3)
                    }
                }
            }
            .onChange(of: storeVM.isPremium) { _, premium in
                if premium { dismiss() }
            }
        }
    }

    // MARK: - Garden Hero

    private var gardenHero: some View {
        ZStack(alignment: .bottom) {
            // Sunset gradient
            LinearGradient(
                colors: [
                    Color(red: 0.22, green: 0.14, blue: 0.09),
                    DS.Colors.amber.opacity(0.5),
                    DS.Colors.gold.opacity(0.3),
                    DS.Colors.background
                ],
                startPoint: .top, endPoint: .bottom
            )
            .frame(height: 380)

            VStack(spacing: DS.Space.md) {
                // Badge
                HStack(spacing: 5) {
                    Image(systemName: "leaf.fill")
                        .foregroundStyle(DS.Colors.green)
                        .font(.system(size: 11))
                    Text("GRATITUDELOG PRO")
                        .font(DS.Fonts.micro)
                        .foregroundStyle(DS.Colors.cream)
                        .tracking(1.5)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(DS.Colors.card.opacity(0.7))
                .clipShape(Capsule())
                .padding(.top, 60)

                // Garden preview grid
                VStack(spacing: 3) {
                    ForEach(0..<3, id: \.self) { row in
                        HStack(spacing: 3) {
                            ForEach(0..<7, id: \.self) { col in
                                let idx = row * 7 + col
                                if idx < tiles.count {
                                    let t = tiles[idx]
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(
                                            RadialGradient(
                                                colors: [t.0.opacity(0.95), t.0.opacity(0.65)],
                                                center: .center, startRadius: 0, endRadius: 10
                                            )
                                        )
                                        .frame(width: 30, height: 30)
                                        .shadow(color: t.0.opacity(0.6), radius: 5)
                                } else {
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(DS.Colors.card.opacity(0.5))
                                        .frame(width: 30, height: 30)
                                }
                            }
                        }
                    }
                }
                .padding(DS.Space.md)
                .background(DS.Colors.card.opacity(0.4))
                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.lg))
                .overlay(
                    RoundedRectangle(cornerRadius: DS.Radius.lg)
                        .stroke(DS.Colors.gold.opacity(0.3), lineWidth: 1)
                )

                VStack(spacing: 4) {
                    Text("Grow Your Garden")
                        .font(DS.Fonts.journalTitle)
                        .foregroundStyle(DS.Colors.cream)
                    Text("Unlimited entries. Beautiful reflections.")
                        .font(DS.Fonts.caption)
                        .foregroundStyle(DS.Colors.cream.opacity(0.7))
                }
                .padding(.bottom, DS.Space.xl)
            }
        }
    }

    // MARK: - Feature Comparison

    private var featureComparison: some View {
        VStack(spacing: DS.Space.sm) {
            // Free features
            VStack(alignment: .leading, spacing: 10) {
                Label("FREE · Already Yours", systemImage: "checkmark.seal")
                    .font(DS.Fonts.micro)
                    .foregroundStyle(DS.Colors.textFaint)
                    .textCase(.uppercase)
                    .tracking(0.8)

                ForEach(["7 free entries to start", "Today's gratitude entry", "Basic entry view"], id: \.self) { feat in
                    featureRow(feat, gold: false)
                }
            }

            Divider().background(DS.Colors.divider)

            // Pro features
            VStack(alignment: .leading, spacing: 10) {
                Label("PRO · Unlock Everything", systemImage: "star.fill")
                    .font(DS.Fonts.micro)
                    .foregroundStyle(DS.Colors.gold)
                    .textCase(.uppercase)
                    .tracking(0.8)

                ForEach([
                    "Unlimited gratitude entries",
                    "Full 52-week garden view",
                    "Monthly reflection & themes",
                    "30-day mood trend chart",
                    "Photo attachments",
                    "Garden color themes"
                ], id: \.self) { feat in
                    featureRow(feat, gold: true)
                }
            }
        }
        .padding(DS.Space.md)
        .goldCard()
    }

    private func featureRow(_ text: String, gold: Bool) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(gold ? DS.Colors.gold : DS.Colors.textFaint)
                .font(.system(size: 16))
            Text(text)
                .font(DS.Fonts.body)
                .foregroundStyle(gold ? DS.Colors.textMain : DS.Colors.textSub)
            Spacer()
        }
    }

    // MARK: - Pricing Cards

    private var pricingCards: some View {
        VStack(spacing: DS.Space.sm) {
            // Yearly
            Button { selectedPlan = "yearly" } label: {
                HStack(spacing: DS.Space.md) {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 8) {
                            Text("Yearly")
                                .font(DS.Fonts.headline)
                                .foregroundStyle(DS.Colors.textMain)
                            Text("BEST VALUE")
                                .font(DS.Fonts.micro)
                                .foregroundStyle(.black)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background(DS.Colors.gold)
                                .clipShape(Capsule())
                        }
                        Text(yearlyMonthly)
                            .font(DS.Fonts.caption)
                            .foregroundStyle(DS.Colors.textFaint)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(yearlyPrice)
                            .font(DS.Fonts.metricSm)
                            .foregroundStyle(DS.Colors.textMain)
                        Text("per year")
                            .font(DS.Fonts.micro)
                            .foregroundStyle(DS.Colors.textFaint)
                    }
                    Image(systemName: selectedPlan == "yearly" ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(selectedPlan == "yearly" ? DS.Colors.gold : DS.Colors.textFaint)
                        .font(.title3)
                }
                .padding(DS.Space.md)
                .background(DS.Colors.card)
                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.lg))
                .overlay(
                    RoundedRectangle(cornerRadius: DS.Radius.lg)
                        .stroke(selectedPlan == "yearly" ? DS.Colors.gold : DS.Colors.divider, lineWidth: selectedPlan == "yearly" ? 2 : 1)
                )
                .shadow(color: selectedPlan == "yearly" ? DS.Colors.gold.opacity(0.2) : .clear, radius: 10)
            }
            .buttonStyle(.plain)

            // Monthly
            Button { selectedPlan = "monthly" } label: {
                HStack(spacing: DS.Space.md) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Monthly")
                            .font(DS.Fonts.headline)
                            .foregroundStyle(DS.Colors.textMain)
                        Text("Billed monthly")
                            .font(DS.Fonts.caption)
                            .foregroundStyle(DS.Colors.textFaint)
                    }
                    Spacer()
                    Text(monthlyPrice)
                        .font(DS.Fonts.headline)
                        .foregroundStyle(DS.Colors.textMain)
                    Image(systemName: selectedPlan == "monthly" ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(selectedPlan == "monthly" ? DS.Colors.gold : DS.Colors.textFaint)
                        .font(.title3)
                }
                .padding(DS.Space.md)
                .background(DS.Colors.card)
                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.lg))
                .overlay(
                    RoundedRectangle(cornerRadius: DS.Radius.lg)
                        .stroke(selectedPlan == "monthly" ? DS.Colors.gold : DS.Colors.divider, lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - CTA

    private var ctaSection: some View {
        VStack(spacing: DS.Space.sm) {
            Button(action: purchase) {
                Group {
                    if isPurchasing {
                        ProgressView().tint(.black).frame(maxWidth: .infinity).padding(.vertical, 17)
                    } else {
                        Text("Start Growing — 7 Days Free")
                            .goldCTAButton()
                    }
                }
            }
            .buttonStyle(.plain)
            .disabled(isPurchasing)

            Text("Then \(yearlyPrice)/year. Cancel anytime in App Store settings.")
                .font(DS.Fonts.micro)
                .foregroundStyle(DS.Colors.textFaint)
                .multilineTextAlignment(.center)

            Button("Restore Purchases") {
                Task { await storeVM.restorePurchases() }
            }
            .font(DS.Fonts.caption)
            .foregroundStyle(DS.Colors.textFaint)
        }
    }

    // MARK: - Legal

    private var legalFooter: some View {
        VStack(spacing: DS.Space.sm) {
            HStack(spacing: DS.Space.md) {
                if let url = URL(string: "https://orca-ai-admin.github.io/app-legal/gratitudelog/privacy") {
                    Link("Privacy Policy", destination: url)
                        .font(DS.Fonts.micro)
                        .foregroundStyle(DS.Colors.textFaint)
                }
                Text("·").font(DS.Fonts.micro).foregroundStyle(DS.Colors.textFaint)
                if let url = URL(string: "https://orca-ai-admin.github.io/app-legal/gratitudelog/terms") {
                    Link("Terms of Use", destination: url)
                        .font(DS.Fonts.micro)
                        .foregroundStyle(DS.Colors.textFaint)
                }
            }
            Text("Subscriptions auto-renew until cancelled in App Store settings.")
                .font(DS.Fonts.micro)
                .foregroundStyle(DS.Colors.textFaint.opacity(0.7))
                .multilineTextAlignment(.center)
        }
    }

    // MARK: - Purchase

    private func purchase() {
        let product = selectedPlan == "yearly" ? storeVM.yearlyProduct : storeVM.monthlyProduct
        guard let product else { return }
        isPurchasing = true
        Task {
            await storeVM.purchase(product)
            await MainActor.run { isPurchasing = false }
        }
    }
}
