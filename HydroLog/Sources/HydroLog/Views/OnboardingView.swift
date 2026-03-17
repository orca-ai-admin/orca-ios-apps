import SwiftUI
import SwiftData

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext

    @State private var page: Int = 0
    @State private var weightLbs: Double = 150
    @State private var dailyGoalOz: Double = 75   // will be recalculated from weight
    @State private var useCustomGoal: Bool = false
    @State private var customGoalText: String = ""
    @State private var reminderStart: Int = 8
    @State private var reminderInterval: Int = 2
    @State private var addedFirstGlass: Bool = false
    @State private var firstGlassProgress: Double = 0

    var onComplete: () -> Void

    var body: some View {
        ZStack {
            DS.Colors.oceanBg.ignoresSafeArea()

            // Page content
            TabView(selection: $page) {
                welcomePage.tag(0)
                goalPage.tag(1)
                firstGlassPage.tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.spring(response: 0.6, dampingFraction: 0.8), value: page)

            // Page dots + button overlay
            VStack {
                Spacer()
                pageFooter
                    .padding(.horizontal, DS.Space.xl)
                    .padding(.bottom, DS.Space.xxl)
            }
        }
        .preferredColorScheme(.dark)
        .onChange(of: weightLbs) { _, newWeight in
            if !useCustomGoal {
                dailyGoalOz = UserProfile.recommendedGoalOz(weightLbs: newWeight)
            }
        }
    }

    // MARK: - Page 0: Welcome
    private var welcomePage: some View {
        VStack(spacing: DS.Space.lg) {
            Spacer()

            // Animated drop
            ZStack {
                // Outer rings
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .strokeBorder(DS.Colors.crystalBlue.opacity(0.15 - Double(i) * 0.04), lineWidth: 1)
                        .frame(width: 160 + CGFloat(i) * 40, height: 160 + CGFloat(i) * 40)
                }

                WaterDropView(progress: 0.68, currentOz: 44, goalOz: 64, diameter: 160)
            }

            VStack(spacing: DS.Space.sm) {
                Text("Stay Hydrated")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(DS.Colors.textPrimary)
                    .multilineTextAlignment(.center)

                Text("Your body is 60% water.\nKeep it that way — feel better, think clearer, recover faster.")
                    .font(DS.Fonts.body)
                    .foregroundStyle(DS.Colors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, DS.Space.lg)
            }

            // Benefits
            VStack(spacing: DS.Space.sm) {
                benefitRow(icon: "bolt.fill", color: DS.Colors.cyanLight,
                           text: "Energy — proper hydration prevents afternoon crashes")
                benefitRow(icon: "face.smiling.fill", color: DS.Colors.crystalBlue,
                           text: "Skin — clear, glowing skin starts with water")
                benefitRow(icon: "figure.run", color: DS.Colors.teal,
                           text: "Recovery — muscles rebuild faster when hydrated")
            }
            .padding(.horizontal, DS.Space.lg)

            Spacer(minLength: 100)
        }
        .tag(0)
    }

    @ViewBuilder
    private func benefitRow(icon: String, color: Color, text: String) -> some View {
        HStack(alignment: .top, spacing: DS.Space.sm) {
            ZStack {
                Circle().fill(color.opacity(0.15)).frame(width: 32, height: 32)
                Image(systemName: icon).font(.system(size: 13)).foregroundStyle(color)
            }
            Text(text)
                .font(DS.Fonts.subhead)
                .foregroundStyle(DS.Colors.textSecondary)
                .multilineTextAlignment(.leading)
            Spacer()
        }
        .padding(DS.Space.sm)
        .background(DS.Colors.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.md))
    }

    // MARK: - Page 1: Goal Setup
    private var goalPage: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: DS.Space.lg) {
                Spacer(minLength: DS.Space.xxl)

                VStack(spacing: DS.Space.xs) {
                    Image(systemName: "target")
                        .font(.system(size: 48))
                        .foregroundStyle(DS.Colors.crystalBlue)
                    Text("Set Your Goal")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundStyle(DS.Colors.textPrimary)
                    Text("We'll calculate your ideal intake based on your weight.")
                        .font(DS.Fonts.subhead)
                        .foregroundStyle(DS.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, DS.Space.lg)
                }

                // Weight slider card
                VStack(alignment: .leading, spacing: DS.Space.sm) {
                    HStack {
                        Text("Your weight")
                            .font(DS.Fonts.headline)
                            .foregroundStyle(DS.Colors.textPrimary)
                        Spacer()
                        Text(String(format: "%.0f lbs", weightLbs))
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundStyle(DS.Colors.crystalBlue)
                    }

                    Slider(value: $weightLbs, in: 80...350, step: 5)
                        .tint(DS.Colors.crystalBlue)
                        .padding(.vertical, DS.Space.xs)

                    HStack {
                        Text("80 lbs")
                        Spacer()
                        Text("350 lbs")
                    }
                    .font(DS.Fonts.caption)
                    .foregroundStyle(DS.Colors.textTertiary)
                }
                .hydroCard()
                .padding(.horizontal, DS.Space.md)

                // Recommended goal display
                VStack(spacing: DS.Space.xs) {
                    Text("Recommended Daily Goal")
                        .font(DS.Fonts.caption)
                        .foregroundStyle(DS.Colors.textSecondary)
                    Text(String(format: "%.0f oz", UserProfile.recommendedGoalOz(weightLbs: weightLbs)))
                        .font(.system(size: 52, weight: .bold, design: .rounded))
                        .foregroundStyle(DS.Colors.crystalBlue)
                    Text(String(format: "≈ %.1f liters / day", UserProfile.recommendedGoalOz(weightLbs: weightLbs) * 0.0295735))
                        .font(DS.Fonts.subhead)
                        .foregroundStyle(DS.Colors.textSecondary)
                }
                .padding(.vertical, DS.Space.md)

                // Preset quick picks
                VStack(alignment: .leading, spacing: DS.Space.sm) {
                    Text("QUICK PRESETS")
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .foregroundStyle(DS.Colors.textTertiary)
                        .tracking(1.2)
                        .padding(.horizontal, DS.Space.md)

                    HStack(spacing: DS.Space.xs) {
                        ForEach([48.0, 64.0, 80.0, 96.0], id: \.self) { oz in
                            let isSelected = !useCustomGoal && abs(dailyGoalOz - oz) < 0.5
                            Button {
                                useCustomGoal = false
                                dailyGoalOz = oz
                                // back-calculate weight display
                                weightLbs = oz * 2
                            } label: {
                                VStack(spacing: 2) {
                                    Text("\(Int(oz))")
                                        .font(.system(size: 18, weight: .bold, design: .rounded))
                                    Text("oz")
                                        .font(DS.Fonts.caption)
                                }
                                .foregroundStyle(isSelected ? .white : DS.Colors.crystalBlue)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, DS.Space.sm)
                                .background(isSelected ? DS.Colors.crystalBlue : DS.Colors.crystalBlue.opacity(0.12))
                                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.md))
                            }
                        }
                    }
                    .padding(.horizontal, DS.Space.md)
                }

                Spacer(minLength: 100)
            }
        }
        .tag(1)
    }

    // MARK: - Page 2: First Glass
    private var firstGlassPage: some View {
        VStack(spacing: DS.Space.lg) {
            Spacer()

            VStack(spacing: DS.Space.xs) {
                Text("Add Your First Glass")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(DS.Colors.textPrimary)
                Text("Tap the drop to see the magic ✨")
                    .font(DS.Fonts.subhead)
                    .foregroundStyle(DS.Colors.textSecondary)
            }

            // Interactive first glass
            Button {
                if !addedFirstGlass {
                    addedFirstGlass = true
                    UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                        firstGlassProgress = 8.0 / max(dailyGoalOz, 1)
                    }
                }
            } label: {
                WaterDropView(
                    progress: firstGlassProgress,
                    currentOz: firstGlassProgress > 0 ? 8 : 0,
                    goalOz: dailyGoalOz,
                    diameter: 220
                )
            }
            .buttonStyle(.plain)
            .disabled(addedFirstGlass)

            if addedFirstGlass {
                VStack(spacing: DS.Space.xs) {
                    Text("Amazing!")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(DS.Colors.crystalBlue)
                    Text("Your journey to better hydration starts now.")
                        .font(DS.Fonts.subhead)
                        .foregroundStyle(DS.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .transition(.scale.combined(with: .opacity))
                .animation(.spring(response: 0.5, dampingFraction: 0.7), value: addedFirstGlass)
            } else {
                Text("Tap the drop to add your first 8oz glass")
                    .font(DS.Fonts.caption)
                    .foregroundStyle(DS.Colors.textTertiary)
            }

            Spacer(minLength: 100)
        }
        .tag(2)
    }

    // MARK: - Footer
    private var pageFooter: some View {
        VStack(spacing: DS.Space.md) {
            // Page indicator dots
            HStack(spacing: 8) {
                ForEach(0..<3, id: \.self) { i in
                    Capsule()
                        .fill(i == page ? DS.Colors.crystalBlue : DS.Colors.crystalBlue.opacity(0.25))
                        .frame(width: i == page ? 24 : 8, height: 8)
                        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: page)
                }
            }

            // CTA Button
            Button(action: handleNext) {
                HStack {
                    Text(ctaLabel)
                        .font(DS.Fonts.headline)
                    if page < 2 {
                        Image(systemName: "arrow.right")
                    }
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    LinearGradient(
                        colors: [DS.Colors.crystalBlue, DS.Colors.deepsea],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.lg))
                .shadow(color: DS.Colors.crystalBlue.opacity(0.35), radius: 12, x: 0, y: 6)
            }
        }
    }

    private var ctaLabel: String {
        switch page {
        case 0: return "Get Started"
        case 1: return "Set My Goal"
        case 2: return addedFirstGlass ? "Start Tracking" : "Skip for Now"
        default: return "Continue"
        }
    }

    private func handleNext() {
        if page < 2 {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                page += 1
            }
        } else {
            saveAndFinish()
        }
    }

    private func saveAndFinish() {
        let goal = useCustomGoal
            ? (Double(customGoalText) ?? UserProfile.recommendedGoalOz(weightLbs: weightLbs))
            : UserProfile.recommendedGoalOz(weightLbs: weightLbs)

        let profile = UserProfile(
            name: "",
            dailyGoalOz: goal,
            weightLbs: weightLbs,
            reminderStartHour: 8,
            reminderEndHour: 22,
            reminderIntervalHours: 2,
            isPro: false,
            onboardingCompleted: true
        )
        modelContext.insert(profile)

        // If they tapped the first glass, save the entry
        if addedFirstGlass {
            let entry = WaterEntry(amount: 8, beverageType: .water)
            modelContext.insert(entry)
        }

        try? modelContext.save()

        Task {
            let granted = await NotificationService.shared.requestAuthorization()
            if granted {
                await NotificationService.shared.scheduleReminders(
                    startHour: 8, endHour: 22, intervalHours: 2
                )
            }
        }

        onComplete()
    }
}

// MARK: - Preview
#Preview {
    OnboardingView { }
        .modelContainer(for: [WaterEntry.self, UserProfile.self], inMemory: true)
        .preferredColorScheme(.dark)
}
