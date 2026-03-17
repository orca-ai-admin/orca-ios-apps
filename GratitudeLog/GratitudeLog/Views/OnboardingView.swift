import SwiftUI

struct OnboardingView: View {
    @Binding var hasCompletedOnboarding: Bool
    @State private var page = 0
    @Environment(JournalViewModel.self) private var vm

    var body: some View {
        ZStack {
            DS.Colors.background.ignoresSafeArea()

            TabView(selection: $page) {
                OnboardPage1(page: $page)
                    .tag(0)
                OnboardPage2(hasCompletedOnboarding: $hasCompletedOnboarding)
                    .environment(vm)
                    .tag(1)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            // Custom page indicator
            VStack {
                Spacer()
                pageIndicator
                    .padding(.bottom, 40)
            }
        }
    }

    private var pageIndicator: some View {
        HStack(spacing: 8) {
            ForEach(0..<2, id: \.self) { i in
                Capsule()
                    .fill(i == page ? DS.Colors.gold : DS.Colors.textFaint)
                    .frame(width: i == page ? 20 : 6, height: 6)
                    .animation(.spring(response: 0.3), value: page)
            }
        }
    }
}

// MARK: - Page 1: Start Seeing the Good

private struct OnboardPage1: View {
    @Binding var page: Int
    @State private var appeared = false

    private let gardenSample: [(Color, CGFloat)] = [
        (.yellow, 0.9), (.pink, 0.85), (.green, 0.95), (.yellow, 0.8), (.pink, 0.9),
        (.green, 0.85), (.yellow, 0.95), (.pink, 0.7), (.green, 0.9), (.yellow, 0.85),
        (.pink, 0.95), (.green, 0.8), (.yellow, 0.9), (.pink, 0.85), (.green, 0.7),
        (.yellow, 0.95), (.pink, 0.9), (.green, 0.85), (.yellow, 0.8), (.pink, 0.95),
        (.green, 0.9), (.yellow, 0.85)
    ]

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Mini garden preview
            VStack(spacing: DS.Space.sm) {
                LazyVGrid(columns: Array(repeating: GridItem(.fixed(22), spacing: 5), count: 7),
                          spacing: 5) {
                    ForEach(0..<21, id: \.self) { i in
                        let sample = gardenSample[i % gardenSample.count]
                        RoundedRectangle(cornerRadius: 5)
                            .fill(
                                RadialGradient(
                                    colors: [sample.0.opacity(sample.1), sample.0.opacity(sample.1 * 0.7)],
                                    center: .center, startRadius: 0, endRadius: 12
                                )
                            )
                            .frame(width: 22, height: 22)
                            .shadow(color: sample.0.opacity(0.5), radius: 4)
                            .scaleEffect(appeared ? 1 : 0.3)
                            .opacity(appeared ? 1 : 0)
                            .animation(
                                .spring(response: 0.5, dampingFraction: 0.7)
                                .delay(Double(i) * 0.04),
                                value: appeared
                            )
                    }
                }
                .padding(.horizontal, DS.Space.xl)

                Text("Your gratitude garden")
                    .font(DS.Fonts.micro)
                    .foregroundStyle(DS.Colors.gold.opacity(0.7))
                    .padding(.top, 4)
            }

            Spacer()

            // Copy
            VStack(spacing: DS.Space.md) {
                Text("Start Seeing\nthe Good")
                    .font(DS.Fonts.journalLg)
                    .foregroundStyle(DS.Colors.textMain)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)

                Text("Research shows that writing three things you're grateful for each day rewires your brain for positivity. GratitudeLog makes it beautiful.")
                    .font(DS.Fonts.journalEntry)
                    .foregroundStyle(DS.Colors.textSub)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, DS.Space.xl)
                    .lineSpacing(5)

                // Garden concept callout
                HStack(spacing: DS.Space.sm) {
                    Image(systemName: "leaf.fill")
                        .foregroundStyle(DS.Colors.green)
                        .font(.system(size: 16))
                    Text("Every entry grows your garden — a living mosaic of everything good in your life.")
                        .font(DS.Fonts.caption)
                        .foregroundStyle(DS.Colors.textSub)
                        .lineSpacing(3)
                }
                .padding(DS.Space.md)
                .background(DS.Colors.green.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: DS.Radius.md)
                        .stroke(DS.Colors.green.opacity(0.2), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.md))
                .padding(.horizontal, DS.Space.xl)
            }

            Spacer()

            Button {
                withAnimation(.easeInOut(duration: 0.3)) { page = 1 }
            } label: {
                Text("Start Growing")
                    .goldCTAButton()
            }
            .buttonStyle(.plain)
            .padding(.horizontal, DS.Space.xl)
            .padding(.bottom, DS.Space.xxl + DS.Space.lg)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.4)) { appeared = true }
        }
    }
}

// MARK: - Page 2: Write Your First Entry

private struct OnboardPage2: View {
    @Binding var hasCompletedOnboarding: Bool
    @Environment(JournalViewModel.self) private var vm
    @State private var notificationRequested = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: DS.Space.lg) {
                Image(systemName: "sun.max.fill")
                    .font(.system(size: 64))

                VStack(spacing: DS.Space.sm) {
                    Text("One last thing")
                        .font(DS.Fonts.journalTitle)
                        .foregroundStyle(DS.Colors.textMain)

                    Text("Let GratitudeLog remind you each evening to write your three gratitudes. Miss a day — no guilt. Your garden is always waiting.")
                        .font(DS.Fonts.journalEntry)
                        .foregroundStyle(DS.Colors.textSub)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, DS.Space.xl)
                        .lineSpacing(5)
                }

                // Notification time preview
                HStack(spacing: DS.Space.sm) {
                    Image(systemName: "bell.fill")
                        .foregroundStyle(DS.Colors.gold)
                    Text("\"Time to count your blessings\"")
                        .font(DS.Fonts.caption)
                        .foregroundStyle(DS.Colors.textSub)
                        .italic()
                    Spacer()
                    Text("9:00 PM")
                        .font(DS.Fonts.micro)
                        .foregroundStyle(DS.Colors.textFaint)
                }
                .padding(DS.Space.md)
                .goldCard()
                .padding(.horizontal, DS.Space.xl)
            }

            Spacer()

            VStack(spacing: DS.Space.sm) {
                Button {
                    vm.requestNotificationPermission()
                    notificationRequested = true
                } label: {
                    Label("Enable Evening Reminder", systemImage: "bell.badge.fill")
                        .goldCTAButton()
                }
                .buttonStyle(.plain)
                .padding(.horizontal, DS.Space.xl)

                Button {
                    complete()
                } label: {
                    Text(notificationRequested ? "Begin Writing →" : "Skip for now")
                        .font(DS.Fonts.caption)
                        .foregroundStyle(DS.Colors.textFaint)
                }
                .buttonStyle(.plain)
            }
            .padding(.bottom, DS.Space.xxl + DS.Space.lg)
        }
        .onChange(of: notificationRequested) { _, requested in
            if requested {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { complete() }
            }
        }
    }

    private func complete() {
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
        withAnimation { hasCompletedOnboarding = true }
    }
}
