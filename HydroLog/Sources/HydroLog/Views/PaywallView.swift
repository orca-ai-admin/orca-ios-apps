import SwiftUI
import StoreKit
import SwiftData

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @Query private var profiles: [UserProfile]

    @State private var storeService = StoreService()
    @State private var isPurchasing = false
    @State private var selectedProductID: String = StoreService.yearlyProductID
    @State private var waveAnimated = false
    @State private var heroProgress: Double = 0.72

    private var isPro: Bool { profiles.first?.isPro == true }
    private var yearlyProduct: Product?  { storeService.products.first { $0.id == StoreService.yearlyProductID } }
    private var monthlyProduct: Product? { storeService.products.first { $0.id == StoreService.monthlyProductID } }

    private var yearlyPriceString: String  { yearlyProduct?.displayPrice ?? "$14.99" }
    private var monthlyPriceString: String { monthlyProduct?.displayPrice ?? "$1.99" }

    private var yearlyMonthlyEquiv: String {
        guard let p = yearlyProduct else { return "≈ $1.25/mo" }
        let m = p.price / 12
        let f = NumberFormatter(); f.numberStyle = .currency; f.locale = p.priceFormatStyle.locale
        return "≈ \(f.string(from: m as NSDecimalNumber) ?? "$1.25")/mo"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                DS.Colors.oceanBg.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        heroSection
                            .padding(.bottom, DS.Space.xl)

                        VStack(spacing: DS.Space.lg) {
                            featureSection
                            priceCards
                            ctaButton
                            restoreAndLinks
                        }
                        .padding(.horizontal, DS.Space.md)
                        .padding(.bottom, DS.Space.xxl)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.clear, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { dismiss() } label: {
                        ZStack {
                            Circle()
                                .fill(DS.Colors.cardSurface.opacity(0.8))
                                .frame(width: 32, height: 32)
                            Image(systemName: "xmark")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(DS.Colors.textSecondary)
                        }
                    }
                }
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                withAnimation(.spring(response: 0.9, dampingFraction: 0.7)) {
                    heroProgress = 0.85
                }
            }
        }
    }

    // MARK: - Hero
    private var heroSection: some View {
        ZStack {
            // Deep water bg
            LinearGradient(
                colors: [Color(hex: "061524"), DS.Colors.oceanBg],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 380)

            VStack(spacing: DS.Space.lg) {
                // Badge
                HStack(spacing: 6) {
                    Image(systemName: "drop.fill")
                        .font(.system(size: 11, weight: .bold))
                    Text("HYDROLOG PRO")
                        .font(.system(size: 11, weight: .heavy, design: .rounded))
                        .tracking(1)
                }
                .foregroundStyle(DS.Colors.cyanLight)
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(DS.Colors.crystalBlue.opacity(0.18))
                .clipShape(Capsule())
                .overlay(Capsule().strokeBorder(DS.Colors.crystalBlue.opacity(0.3), lineWidth: 1))
                .padding(.top, DS.Space.xxl + DS.Space.md)

                // Hero wave drop
                WaterDropView(
                    progress: heroProgress,
                    currentOz: heroProgress * 64,
                    goalOz: 64,
                    diameter: 170
                )

                VStack(spacing: DS.Space.xs) {
                    Text("Hydrate Smarter")
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundStyle(DS.Colors.textPrimary)
                    Text("Beautiful tracking. Intelligent reminders.\nMeet your goal every single day.")
                        .font(DS.Fonts.subhead)
                        .foregroundStyle(DS.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.bottom, DS.Space.lg)
            }
        }
    }

    // MARK: - Features
    private var featureSection: some View {
        VStack(spacing: 0) {
            // Free features
            VStack(spacing: 0) {
                featureHeader(title: "FREE — Already Yours", icon: "checkmark.circle", color: DS.Colors.textSecondary)
                featureRow(text: "Log daily water intake", included: true, pro: false)
                featureRow(text: "Basic daily progress", included: true, pro: false)
                featureRow(text: "7-day history", included: true, pro: false)
            }

            Divider().background(DS.Colors.divider).padding(.vertical, DS.Space.sm)

            // Pro features
            VStack(spacing: 0) {
                featureHeader(title: "PRO — Unlock Everything", icon: "star.fill", color: DS.Colors.crystalBlue)
                featureRow(text: "Beverage types with hydration math", included: true, pro: true)
                featureRow(text: "Smart reminders (skip when goal met)", included: true, pro: true)
                featureRow(text: "Full history & all-time trends", included: true, pro: true)
                featureRow(text: "Weekly & monthly charts", included: true, pro: true)
                featureRow(text: "Streak tracking & milestones", included: true, pro: true)
                featureRow(text: "CSV export", included: true, pro: true)
            }
        }
        .background(DS.Colors.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.lg))
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.lg)
                .strokeBorder(DS.Colors.cardBorder, lineWidth: 1)
        )
    }

    @ViewBuilder
    private func featureHeader(title: String, icon: String, color: Color) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 11))
            Text(title)
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .tracking(0.5)
        }
        .foregroundStyle(color)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, DS.Space.md)
        .padding(.vertical, DS.Space.sm)
    }

    @ViewBuilder
    private func featureRow(text: String, included: Bool, pro: Bool) -> some View {
        HStack(spacing: DS.Space.sm) {
            Image(systemName: included ? "checkmark.circle.fill" : "xmark.circle")
                .font(.system(size: 18))
                .foregroundStyle(pro ? DS.Colors.crystalBlue : DS.Colors.textTertiary)
            Text(text)
                .font(DS.Fonts.body)
                .foregroundStyle(pro ? DS.Colors.textPrimary : DS.Colors.textSecondary)
            Spacer()
        }
        .padding(.horizontal, DS.Space.md)
        .padding(.vertical, 8)
    }

    // MARK: - Price Cards
    private var priceCards: some View {
        VStack(spacing: DS.Space.sm) {
            // Yearly — highlighted
            Button { selectedProductID = StoreService.yearlyProductID } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 8) {
                            Text("Yearly")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundStyle(DS.Colors.textPrimary)
                            Text("BEST VALUE")
                                .font(.system(size: 9, weight: .heavy, design: .rounded))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(DS.Colors.crystalBlue)
                                .clipShape(Capsule())
                        }
                        Text(yearlyMonthlyEquiv)
                            .font(DS.Fonts.caption)
                            .foregroundStyle(DS.Colors.textSecondary)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(yearlyPriceString)
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundStyle(DS.Colors.textPrimary)
                        Text("per year")
                            .font(DS.Fonts.caption)
                            .foregroundStyle(DS.Colors.textTertiary)
                    }
                    Image(systemName: selectedProductID == StoreService.yearlyProductID
                          ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(selectedProductID == StoreService.yearlyProductID
                                         ? DS.Colors.crystalBlue : DS.Colors.textTertiary)
                        .font(.title3)
                        .padding(.leading, 8)
                }
                .padding(DS.Space.md)
                .background(DS.Colors.cardSurface)
                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.lg))
                .overlay(
                    RoundedRectangle(cornerRadius: DS.Radius.lg)
                        .strokeBorder(
                            selectedProductID == StoreService.yearlyProductID
                                ? DS.Colors.crystalBlue : DS.Colors.cardBorder,
                            lineWidth: selectedProductID == StoreService.yearlyProductID ? 2 : 1
                        )
                )
                .shadow(
                    color: selectedProductID == StoreService.yearlyProductID
                        ? DS.Colors.crystalBlue.opacity(0.25) : .clear,
                    radius: 12, x: 0, y: 4
                )
            }
            .buttonStyle(.plain)

            // Monthly
            Button { selectedProductID = StoreService.monthlyProductID } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Monthly")
                            .font(DS.Fonts.headline)
                            .foregroundStyle(DS.Colors.textPrimary)
                        Text("Billed monthly, cancel anytime")
                            .font(DS.Fonts.caption)
                            .foregroundStyle(DS.Colors.textSecondary)
                    }
                    Spacer()
                    Text(monthlyPriceString)
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundStyle(DS.Colors.textPrimary)
                    Image(systemName: selectedProductID == StoreService.monthlyProductID
                          ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(selectedProductID == StoreService.monthlyProductID
                                         ? DS.Colors.crystalBlue : DS.Colors.textTertiary)
                        .font(.title3)
                        .padding(.leading, 8)
                }
                .padding(DS.Space.md)
                .background(DS.Colors.cardSurface)
                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.lg))
                .overlay(
                    RoundedRectangle(cornerRadius: DS.Radius.lg)
                        .strokeBorder(
                            selectedProductID == StoreService.monthlyProductID
                                ? DS.Colors.crystalBlue : DS.Colors.cardBorder,
                            lineWidth: selectedProductID == StoreService.monthlyProductID ? 2 : 1
                        )
                )
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - CTA
    private var ctaButton: some View {
        VStack(spacing: DS.Space.sm) {
            Button(action: purchase) {
                Group {
                    if isPurchasing {
                        ProgressView()
                            .tint(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                    } else {
                        Text("Start 7-Day Free Trial")
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                    }
                }
            }
            .background(
                LinearGradient(
                    colors: [DS.Colors.crystalBlue, DS.Colors.deepsea],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.lg))
            .disabled(isPurchasing)
            .shadow(color: DS.Colors.crystalBlue.opacity(0.4), radius: 16, x: 0, y: 6)

            Text(selectedProductID == StoreService.yearlyProductID
                 ? "Then \(yearlyPriceString)/year. Cancel anytime."
                 : "Then \(monthlyPriceString)/month. Cancel anytime.")
                .font(DS.Fonts.caption)
                .foregroundStyle(DS.Colors.textTertiary)
                .multilineTextAlignment(.center)
        }
    }

    private var restoreAndLinks: some View {
        VStack(spacing: DS.Space.sm) {
            Button("Restore Purchases") {
                Task { await storeService.restorePurchases() }
            }
            .font(DS.Fonts.footnote)
            .foregroundStyle(DS.Colors.textSecondary)

            HStack(spacing: DS.Space.md) {
                if let url = URL(string: "https://orca-ai-admin.github.io/app-legal/hydrolog/privacy") {
                    Link("Privacy Policy", destination: url)
                }
                Text("·").foregroundStyle(DS.Colors.textTertiary)
                if let url = URL(string: "https://orca-ai-admin.github.io/app-legal/hydrolog/terms") {
                    Link("Terms of Use", destination: url)
                }
            }
            .font(DS.Fonts.caption)
            .foregroundStyle(DS.Colors.textTertiary)

            Text("Subscriptions auto-renew until cancelled. Manage in App Store settings.")
                .font(.system(size: 10, design: .rounded))
                .foregroundStyle(DS.Colors.textTertiary)
                .multilineTextAlignment(.center)
        }
    }

    private func purchase() {
        let product = selectedProductID == StoreService.yearlyProductID ? yearlyProduct : monthlyProduct
        guard let product else { return }
        isPurchasing = true
        Task {
            await storeService.purchase(product)
            isPurchasing = false
            if storeService.isPro { dismiss() }
        }
    }
}

// MARK: - Preview
#Preview {
    PaywallView()
        .modelContainer(for: [UserProfile.self], inMemory: true)
        .preferredColorScheme(.dark)
}
