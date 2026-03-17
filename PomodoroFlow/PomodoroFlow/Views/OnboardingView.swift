// OnboardingView.swift — PomodoroFlow
// 3-screen zen onboarding: Focus deeper → Pick rhythm → Start first session
import SwiftUI

struct OnboardingView: View {
    @State private var page = 0
    @State private var selectedPreset: TimerPreset = .classic
    @State private var settings = AppSettings.shared
    @State private var showingPaywall = false

    private let totalPages = 3

    var body: some View {
        ZStack {
            DS.Colors.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // Page content
                TabView(selection: $page) {
                    page0.tag(0)
                    page1.tag(1)
                    page2.tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut, value: page)

                // Bottom controls
                bottomControls
                    .padding(.horizontal, DS.Spacing.lg)
                    .padding(.bottom, DS.Spacing.xl)
            }
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showingPaywall) {
            PaywallView(onDismiss: {
                settings.hasCompletedOnboarding = true
            })
        }
    }

    // MARK: - Page 0: Focus deeper, not longer

    private var page0: some View {
        VStack(spacing: DS.Spacing.xl) {
            Spacer()
            // Ambient glow illustration
            ZStack {
                Circle()
                    .fill(DS.Colors.focus.opacity(0.08))
                    .frame(width: 220, height: 220)
                Circle()
                    .fill(DS.Colors.focus.opacity(0.06))
                    .frame(width: 160, height: 160)
                // Timer arc
                Circle()
                    .trim(from: 0, to: 0.72)
                    .stroke(DS.Colors.focus, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .frame(width: 120, height: 120)
                    .rotationEffect(.degrees(-90))
                    .softGlow(DS.Colors.focus, intensity: 0.8)
                Text("25:00")
                    .font(DS.Typography.timerMedium)
                    .foregroundStyle(DS.Colors.focus)
                    .softGlow(DS.Colors.focus, intensity: 0.5)
            }

            VStack(spacing: DS.Spacing.md) {
                Text("Focus deeper,\nnot longer")
                    .font(.system(size: 34, weight: .light))
                    .foregroundStyle(DS.Colors.textPrimary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)

                Text("The Pomodoro Technique breaks work into focused sprints followed by restorative breaks. PomodoroFlow adds one thing: a mirror that shows exactly how productive you really are.")
                    .font(DS.Typography.callout)
                    .foregroundStyle(DS.Colors.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .padding(.horizontal, DS.Spacing.xs)
            }

            Spacer()
            Spacer()
        }
        .padding(.horizontal, DS.Spacing.lg)
    }

    // MARK: - Page 1: Pick your rhythm

    private var page1: some View {
        VStack(spacing: DS.Spacing.lg) {
            Spacer()

            VStack(spacing: DS.Spacing.sm) {
                Text("Pick your rhythm")
                    .font(.system(size: 28, weight: .light))
                    .foregroundStyle(DS.Colors.textPrimary)
                Text("You can change this any time in settings.")
                    .font(DS.Typography.subheadline)
                    .foregroundStyle(DS.Colors.textSecondary)
            }
            .padding(.bottom, DS.Spacing.xs)

            VStack(spacing: DS.Spacing.sm) {
                ForEach([TimerPreset.classic, .deepWork, .sprint]) { preset in
                    presetCard(preset)
                }
            }

            Spacer()
        }
        .padding(.horizontal, DS.Spacing.lg)
    }

    private func presetCard(_ preset: TimerPreset) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedPreset = preset
            }
        } label: {
            HStack(spacing: DS.Spacing.md) {
                Image(systemName: preset.icon)
                    .font(.system(size: 20, weight: .light))
                    .foregroundStyle(
                        selectedPreset == preset ? DS.Colors.focus : DS.Colors.textSecondary
                    )
                    .frame(width: 28)

                VStack(alignment: .leading, spacing: 3) {
                    Text(preset.rawValue)
                        .font(DS.Typography.headline)
                        .foregroundStyle(DS.Colors.textPrimary)
                    Text(preset.description)
                        .font(DS.Typography.caption)
                        .foregroundStyle(DS.Colors.textSecondary)
                }

                Spacer()

                if selectedPreset == preset {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(DS.Colors.focus)
                        .font(.system(size: 20))
                } else {
                    Image(systemName: "circle")
                        .foregroundStyle(DS.Colors.textTertiary)
                        .font(.system(size: 20))
                }
            }
            .padding(DS.Spacing.md)
            .background(
                selectedPreset == preset
                    ? DS.Colors.focus.opacity(0.08)
                    : DS.Colors.cardBg
            )
            .cornerRadius(DS.Radius.lg)
            .overlay(
                RoundedRectangle(cornerRadius: DS.Radius.lg)
                    .stroke(
                        selectedPreset == preset
                            ? DS.Colors.focus.opacity(0.4)
                            : DS.Colors.cardBorder,
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Page 2: Start first session

    private var page2: some View {
        VStack(spacing: DS.Spacing.xl) {
            Spacer()

            // Animated ready state
            ZStack {
                Circle()
                    .fill(DS.Colors.shortBreak.opacity(0.06))
                    .frame(width: 200, height: 200)
                Circle()
                    .stroke(DS.Colors.shortBreak.opacity(0.3), lineWidth: 2)
                    .frame(width: 140, height: 140)
                Image(systemName: "play.fill")
                    .font(.system(size: 42, weight: .ultraLight))
                    .foregroundStyle(DS.Colors.shortBreak)
                    .softGlow(DS.Colors.shortBreak, intensity: 0.6)
            }

            VStack(spacing: DS.Spacing.md) {
                Text("Your study starts\nnow")
                    .font(.system(size: 34, weight: .light))
                    .foregroundStyle(DS.Colors.textPrimary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)

                Text("Start your first session and\nwatch your focus story unfold.")
                    .font(DS.Typography.callout)
                    .foregroundStyle(DS.Colors.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
            }

            Spacer()
            Spacer()
        }
        .padding(.horizontal, DS.Spacing.lg)
    }

    // MARK: - Bottom Controls

    private var bottomControls: some View {
        VStack(spacing: DS.Spacing.md) {
            // Page dots
            HStack(spacing: 6) {
                ForEach(0..<totalPages, id: \.self) { i in
                    Capsule()
                        .fill(i == page ? DS.Colors.focus : DS.Colors.textTertiary.opacity(0.4))
                        .frame(width: i == page ? 20 : 6, height: 6)
                        .animation(.easeInOut(duration: 0.25), value: page)
                }
            }
            .padding(.bottom, DS.Spacing.xs)

            // Primary button
            if page < totalPages - 1 {
                Button {
                    withAnimation { page += 1 }
                } label: {
                    Text("Continue")
                        .font(DS.Typography.headline)
                        .foregroundStyle(DS.Colors.background)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(DS.Colors.focus)
                        .cornerRadius(DS.Radius.lg)
                        .softGlow(DS.Colors.focus, intensity: 0.4)
                }
                .buttonStyle(ZenButtonStyle())
            } else {
                // Final page — primary: Start
                Button {
                    settings.selectedPreset = selectedPreset
                    settings.hasCompletedOnboarding = true
                } label: {
                    Text("Start my first session")
                        .font(DS.Typography.headline)
                        .foregroundStyle(DS.Colors.background)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(DS.Colors.focus)
                        .cornerRadius(DS.Radius.lg)
                        .softGlow(DS.Colors.focus, intensity: 0.4)
                }
                .buttonStyle(ZenButtonStyle())

                Button {
                    showingPaywall = true
                } label: {
                    HStack(spacing: DS.Spacing.xs) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 13))
                        Text("Master Your Focus — Pro")
                            .font(DS.Typography.subheadline)
                    }
                    .foregroundStyle(DS.Colors.focus.opacity(0.8))
                }
                .buttonStyle(.plain)
            }
        }
    }
}
