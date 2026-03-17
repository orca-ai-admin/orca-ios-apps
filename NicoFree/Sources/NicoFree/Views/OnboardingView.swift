import SwiftUI
import SwiftData

// MARK: - Onboarding — 3 screens, victorious tone
// Screen 1: "The best decision" + input: cigs/day, price/pack, quit date
// Screen 2: Body healing timeline preview
// Screen 3: "Let's do this" CTA
struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext

    @State private var page = 0

    // Inputs
    @State private var quitDate: Date           = Date()
    @State private var cigarettesPerDay: Double = 20
    @State private var packPrice: Double        = 10.0
    @State private var packSize: Double         = 20

    var body: some View {
        ZStack {
            DS.Colors.appBackground.ignoresSafeArea()

            TabView(selection: $page) {
                Screen1(
                    quitDate: $quitDate,
                    cigarettesPerDay: $cigarettesPerDay,
                    packPrice: $packPrice,
                    packSize: $packSize,
                    onNext: { withAnimation(.spring()) { page = 1 } }
                )
                .tag(0)

                Screen2(onNext: { withAnimation(.spring()) { page = 2 } })
                    .tag(1)

                Screen3(onStart: finishOnboarding)
                    .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea()

            // Page dots
            VStack {
                Spacer()
                HStack(spacing: 8) {
                    ForEach(0..<3) { i in
                        Capsule()
                            .fill(page == i ? DS.Colors.gold : DS.Colors.textMuted)
                            .frame(width: page == i ? 20 : 6, height: 6)
                            .animation(.spring(duration: 0.3), value: page)
                    }
                }
                .padding(.bottom, 36)
            }
        }
        .preferredColorScheme(.dark)
    }

    private func finishOnboarding() {
        let session = QuitSession(
            quitDate: quitDate,
            cigarettesPerDay: Int(cigarettesPerDay),
            packPrice: packPrice,
            packSize: Int(packSize),
            motivation: "Health"
        )
        modelContext.insert(session)

        let notifService = NotificationService()
        let qd = quitDate
        Task {
            let granted = await notifService.requestPermission()
            if granted {
                notifService.scheduleMilestoneNotifications(for: qd)
            }
        }
    }
}

// MARK: - Screen 1: The Decision
private struct Screen1: View {
    @Binding var quitDate: Date
    @Binding var cigarettesPerDay: Double
    @Binding var packPrice: Double
    @Binding var packSize: Double
    let onNext: () -> Void

    @State private var appeared = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: DS.Space.lg) {
                Spacer(minLength: DS.Space.xxl)

                // Headline
                VStack(spacing: DS.Space.sm) {
                    Text("You're making the")
                        .font(.system(size: 30, weight: .light, design: .rounded))
                        .foregroundStyle(DS.Colors.textSecondary)
                    Text("best decision")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundStyle(DS.Colors.gold)
                    Text("of your life.")
                        .font(.system(size: 30, weight: .light, design: .rounded))
                        .foregroundStyle(DS.Colors.textSecondary)
                }
                .multilineTextAlignment(.center)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 20)

                // Input card
                VStack(spacing: DS.Space.md) {
                    // Quit date
                    VStack(alignment: .leading, spacing: DS.Space.xs) {
                        Label("Quit date & time", systemImage: "calendar")
                            .font(DS.Fonts.subhead)
                            .foregroundStyle(DS.Colors.textSecondary)
                        DatePicker(
                            "Quit Date",
                            selection: $quitDate,
                            in: ...Date(),
                            displayedComponents: [.date, .hourAndMinute]
                        )
                        .datePickerStyle(.compact)
                        .labelsHidden()
                        .tint(DS.Colors.gold)
                        .colorScheme(.dark)
                    }

                    Divider().background(DS.Colors.goldBorder)

                    // Cigarettes per day
                    OnboardSlider(
                        icon: "smoke.fill",
                        label: "Cigarettes per day",
                        value: $cigarettesPerDay,
                        range: 1...60,
                        step: 1,
                        displayValue: "\(Int(cigarettesPerDay))"
                    )

                    Divider().background(DS.Colors.goldBorder)

                    // Pack price
                    OnboardSlider(
                        icon: "dollarsign.circle.fill",
                        label: "Price per pack",
                        value: $packPrice,
                        range: 1...30,
                        step: 0.5,
                        displayValue: packPrice.formatted(.currency(code: Locale.current.currency?.identifier ?? "USD"))
                    )

                    Divider().background(DS.Colors.goldBorder)

                    // Pack size
                    OnboardSlider(
                        icon: "list.number",
                        label: "Cigarettes per pack",
                        value: $packSize,
                        range: 10...25,
                        step: 5,
                        displayValue: "\(Int(packSize))"
                    )
                }
                .padding(DS.Space.md)
                .goldCard()
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 30)

                Button("Continue →", action: onNext)
                    .buttonStyle(GoldPrimaryButtonStyle())
                    .opacity(appeared ? 1 : 0)
                    .padding(.bottom, 80)
            }
            .padding(.horizontal, DS.Space.md)
        }
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.8).delay(0.1)) {
                appeared = true
            }
        }
    }
}

// MARK: - Screen 2: Timeline Preview
private struct Screen2: View {
    let onNext: () -> Void
    @State private var appeared = false

    private let previews: [(icon: String, time: String, title: String, body: String)] = [
        ("heart.fill",    "20 min",  "Heart rate drops",           "Blood pressure begins returning to normal."),
        ("lungs.fill",    "8 hrs",   "Carbon monoxide clears",     "Oxygen levels in your blood return to normal."),
        ("nose",          "48 hrs",  "Taste & smell return",       "Nerve endings begin regrowing. Food tastes amazing."),
        ("figure.walk",   "2 weeks", "Circulation improves",       "Walking and exercise get noticeably easier."),
        ("leaf.fill",     "1 month", "Lung function up",           "Cilia regenerate. Breathing improves 30%."),
        ("shield.fill",   "1 year",  "Heart disease risk halved",  "Your cardiovascular risk drops dramatically."),
    ]

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(spacing: DS.Space.lg) {
                    Spacer(minLength: DS.Space.xxl)

                    VStack(spacing: DS.Space.xs) {
                        Text("Your body starts")
                            .font(.system(size: 28, weight: .light, design: .rounded))
                            .foregroundStyle(DS.Colors.textSecondary)
                        Text("healing immediately")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundStyle(DS.Colors.gold)
                    }
                    .multilineTextAlignment(.center)
                    .opacity(appeared ? 1 : 0)

                    VStack(spacing: 0) {
                        ForEach(Array(previews.enumerated()), id: \.offset) { idx, item in
                            TimelinePreviewRow(
                                icon: item.icon,
                                time: item.time,
                                title: item.title,
                                description: item.body,
                                index: idx
                            )
                            if idx < previews.count - 1 {
                                Rectangle()
                                    .fill(DS.Colors.goldBorder)
                                    .frame(width: 1.5, height: 20)
                                    .padding(.leading, 22)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.leading, DS.Space.md + 8)
                            }
                        }
                    }
                    .padding(DS.Space.md)
                    .goldCard()
                    .opacity(appeared ? 1 : 0)

                    Button("This is my timeline →", action: onNext)
                        .buttonStyle(GoldPrimaryButtonStyle())
                        .opacity(appeared ? 1 : 0)
                        .padding(.bottom, 80)
                }
                .padding(.horizontal, DS.Space.md)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.8).delay(0.15)) {
                appeared = true
            }
        }
    }
}

private struct TimelinePreviewRow: View {
    let icon: String
    let time: String
    let title: String
    let description: String
    let index: Int

    @State private var appeared = false

    var body: some View {
        HStack(alignment: .top, spacing: DS.Space.md) {
            // Icon dot
            ZStack {
                Circle()
                    .fill(DS.Colors.goldSubtle)
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundStyle(DS.Colors.gold)
            }
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: DS.Space.sm) {
                    Text(time)
                        .font(DS.Fonts.micro)
                        .foregroundStyle(DS.Colors.gold)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(DS.Colors.goldSubtle)
                        .clipShape(Capsule())
                    Text(title)
                        .font(DS.Fonts.subhead)
                        .foregroundStyle(DS.Colors.textPrimary)
                }
                Text(description)
                    .font(DS.Fonts.caption)
                    .foregroundStyle(DS.Colors.textSecondary)
            }
            .padding(.vertical, DS.Space.sm)
        }
        .opacity(appeared ? 1 : 0)
        .offset(x: appeared ? 0 : -20)
        .onAppear {
            withAnimation(.spring(response: 0.5).delay(Double(index) * 0.08)) {
                appeared = true
            }
        }
    }
}

// MARK: - Screen 3: Let's Do This
private struct Screen3: View {
    let onStart: () -> Void
    @State private var appeared = false
    @State private var pulseGold = false

    var body: some View {
        VStack(spacing: DS.Space.xl) {
            Spacer()

            // Victory symbol
            ZStack {
                Circle()
                    .fill(DS.Colors.goldSubtle)
                    .frame(width: 120, height: 120)
                    .scaleEffect(pulseGold ? 1.1 : 1.0)
                    .animation(
                        .easeInOut(duration: 1.8).repeatForever(autoreverses: true),
                        value: pulseGold
                    )
                Circle()
                    .strokeBorder(DS.Colors.goldBorder, lineWidth: 1.5)
                    .frame(width: 120, height: 120)
                Image(systemName: "trophy.fill")
                    .font(.system(size: 52))
            }
            .opacity(appeared ? 1 : 0)
            .scaleEffect(appeared ? 1 : 0.5)

            VStack(spacing: DS.Space.sm) {
                Text("Let's do this.")
                    .font(.system(size: 38, weight: .bold, design: .rounded))
                    .foregroundStyle(DS.Colors.gold)
                Text("Your smoke-free life starts the moment\nyou press the button below.")
                    .font(DS.Fonts.body)
                    .foregroundStyle(DS.Colors.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 20)

            // Stats preview
            HStack(spacing: DS.Space.md) {
                previewBadge(icon: "heart.fill", color: DS.Colors.emerald, label: "Body healing")
                previewBadge(icon: "dollarsign.circle.fill", color: DS.Colors.gold, label: "Saving money")
                previewBadge(icon: "chart.line.downtrend.xyaxis", color: DS.Colors.textSecondary, label: "Less cravings")
            }
            .opacity(appeared ? 1 : 0)

            Spacer()

            Button("Start My Smoke-Free Life", action: onStart)
                .buttonStyle(GoldPrimaryButtonStyle())
                .padding(.horizontal, DS.Space.md)
                .shadow(color: DS.Colors.goldGlow, radius: 20)
                .opacity(appeared ? 1 : 0)
                .padding(.bottom, DS.Space.xxl)
        }
        .padding(.horizontal, DS.Space.md)
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.75).delay(0.15)) {
                appeared = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                pulseGold = true
            }
        }
    }

    @ViewBuilder
    private func previewBadge(icon: String, color: Color, label: String) -> some View {
        VStack(spacing: DS.Space.xs) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundStyle(color)
            Text(label)
                .font(DS.Fonts.micro)
                .foregroundStyle(DS.Colors.textMuted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(DS.Space.sm)
        .goldCard()
    }
}

// MARK: - Shared Slider Component
private struct OnboardSlider: View {
    let icon: String
    let label: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    let displayValue: String

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Space.xs) {
            HStack {
                Label(label, systemImage: icon)
                    .font(DS.Fonts.subhead)
                    .foregroundStyle(DS.Colors.textSecondary)
                Spacer()
                Text(displayValue)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(DS.Colors.gold)
            }
            Slider(value: $value, in: range, step: step)
                .tint(DS.Colors.gold)
        }
    }
}
