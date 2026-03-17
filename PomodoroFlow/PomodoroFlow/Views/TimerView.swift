// TimerView.swift — PomodoroFlow
// Zen Focus: calm circular timer with warm amber glow
import SwiftUI
import SwiftData

struct TimerView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var timerVM: TimerViewModel
    @State private var showingTaskInput = false
    @State private var glowPulse = false

    private var sessionColor: Color { timerVM.currentSessionType.zenColor }

    var body: some View {
        NavigationStack {
            ZStack {
                DS.Colors.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        // Header
                        headerSection
                            .padding(.top, DS.Spacing.md)
                            .padding(.horizontal, DS.Spacing.lg)

                        // Session type selector
                        sessionTypeSelector
                            .padding(.top, DS.Spacing.lg)
                            .padding(.horizontal, DS.Spacing.lg)

                        // Hero timer ring
                        timerRing
                            .padding(.top, DS.Spacing.xl)

                        // Session counter
                        if timerVM.currentSessionType == .work {
                            Text(timerVM.sessionCounterLabel)
                                .font(DS.Typography.footnote)
                                .foregroundStyle(DS.Colors.textSecondary)
                                .padding(.top, DS.Spacing.sm)
                        }

                        // Task label
                        taskLabelButton
                            .padding(.top, DS.Spacing.lg)
                            .padding(.horizontal, DS.Spacing.lg)

                        // Primary controls
                        controlsSection
                            .padding(.top, DS.Spacing.lg)
                            .padding(.horizontal, DS.Spacing.lg)

                        // Today's count chip
                        if timerVM.completedSessionsToday > 0 {
                            todayChip
                                .padding(.top, DS.Spacing.md)
                        }

                        Spacer(minLength: DS.Spacing.xxl)
                    }
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(DS.Colors.background, for: .navigationBar)
            .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $showingTaskInput) {
            TaskInputSheet(taskLabel: $timerVM.taskLabel)
        }
        .onAppear {
            timerVM.setup(modelContext: modelContext)
            startGlowAnimation()
        }
    }

    // MARK: - Subviews

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("PomodoroFlow")
                    .font(DS.Typography.title3)
                    .foregroundStyle(DS.Colors.textPrimary)
                Text(timerVM.currentSessionType.zenLabel)
                    .font(DS.Typography.footnote)
                    .foregroundStyle(sessionColor)
            }
            Spacer()
        }
    }

    private var sessionTypeSelector: some View {
        HStack(spacing: DS.Spacing.xs) {
            ForEach(SessionType.allCases, id: \.self) { type in
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        timerVM.currentSessionType = type
                        timerVM.reset()
                    }
                } label: {
                    Text(type.zenLabel)
                        .font(DS.Typography.caption)
                        .foregroundStyle(
                            timerVM.currentSessionType == type
                                ? type.zenColor
                                : DS.Colors.textTertiary
                        )
                        .padding(.horizontal, DS.Spacing.sm)
                        .padding(.vertical, DS.Spacing.xxs + 2)
                        .background(
                            timerVM.currentSessionType == type
                                ? type.zenColor.opacity(0.12)
                                : Color.clear
                        )
                        .overlay(
                            Capsule()
                                .stroke(
                                    timerVM.currentSessionType == type
                                        ? type.zenColor.opacity(0.4)
                                        : DS.Colors.cardBorder,
                                    lineWidth: 1
                                )
                        )
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var timerRing: some View {
        ZStack {
            // Outer ambient glow (only during focus)
            if timerVM.currentSessionType == .work && timerVM.timerState == .running {
                Circle()
                    .fill(sessionColor.opacity(glowPulse ? 0.06 : 0.03))
                    .frame(width: 320, height: 320)
                    .animation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true), value: glowPulse)
            }

            // Track ring
            Circle()
                .stroke(sessionColor.opacity(0.12), lineWidth: 3)
                .frame(width: 260, height: 260)

            // Progress arc
            Circle()
                .trim(from: 0, to: timerVM.progress)
                .stroke(
                    sessionColor,
                    style: StrokeStyle(lineWidth: 3, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .frame(width: 260, height: 260)
                .animation(.linear(duration: 1), value: timerVM.progress)
                .softGlow(sessionColor, intensity: timerVM.timerState == .running ? 1.0 : 0.3)

            // Inner content
            VStack(spacing: DS.Spacing.xs) {
                // Timer display — 80pt light
                Text(timerVM.timeString)
                    .font(DS.Typography.timerDisplay)
                    .foregroundStyle(sessionColor)
                    .contentTransition(.numericText())
                    .monospacedDigit()
                    .softGlow(sessionColor, intensity: timerVM.timerState == .running ? 0.6 : 0.2)

                // State label
                if timerVM.timerState == .running {
                    Text("focusing")
                        .font(DS.Typography.caption2)
                        .foregroundStyle(sessionColor.opacity(0.7))
                        .transition(.opacity)
                } else if timerVM.timerState == .paused {
                    Text("paused")
                        .font(DS.Typography.caption2)
                        .foregroundStyle(DS.Colors.textTertiary)
                        .transition(.opacity)
                }
            }
        }
    }

    private var taskLabelButton: some View {
        Button { showingTaskInput = true } label: {
            HStack(spacing: DS.Spacing.xs) {
                Image(systemName: "pencil")
                    .font(.system(size: 13))
                    .foregroundStyle(DS.Colors.textTertiary)
                Text(timerVM.taskLabel.isEmpty ? "What are you working on?" : timerVM.taskLabel)
                    .font(DS.Typography.subheadline)
                    .foregroundStyle(
                        timerVM.taskLabel.isEmpty
                            ? DS.Colors.textTertiary
                            : DS.Colors.textSecondary
                    )
                    .lineLimit(1)
                Spacer()
            }
            .padding(.horizontal, DS.Spacing.md)
            .padding(.vertical, DS.Spacing.sm)
            .background(DS.Colors.cardBg)
            .cornerRadius(DS.Radius.md)
            .overlay(
                RoundedRectangle(cornerRadius: DS.Radius.md)
                    .stroke(DS.Colors.cardBorder, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var controlsSection: some View {
        VStack(spacing: DS.Spacing.sm) {
            // Primary: Start / Pause
            primaryButton

            // Secondary row: Reset + Skip
            HStack(spacing: DS.Spacing.sm) {
                secondaryButton(label: "Reset", icon: "arrow.counterclockwise") {
                    timerVM.reset()
                }
                secondaryButton(label: "Skip", icon: "forward.end") {
                    timerVM.skipToNext()
                }
            }
        }
    }

    private var primaryButton: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.15)) {
                if timerVM.timerState == .running {
                    timerVM.pause()
                } else {
                    timerVM.start()
                }
            }
        } label: {
            HStack(spacing: DS.Spacing.sm) {
                Image(systemName: timerVM.timerState == .running ? "pause" : "play.fill")
                    .font(.system(size: 18, weight: .light))
                Text(timerVM.timerState == .running ? "Pause" : "Start")
                    .font(.system(size: 18, weight: .light))
            }
            .foregroundStyle(DS.Colors.background)
            .frame(maxWidth: .infinity)
            .frame(height: 58)
            .background(sessionColor)
            .cornerRadius(DS.Radius.lg)
            .softGlow(sessionColor, intensity: timerVM.timerState == .running ? 0.6 : 0.3)
        }
        .buttonStyle(ZenButtonStyle())
    }

    private func secondaryButton(label: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: DS.Spacing.xxs) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .light))
                Text(label)
                    .font(DS.Typography.subheadline)
            }
            .foregroundStyle(DS.Colors.textSecondary)
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(DS.Colors.cardBg)
            .cornerRadius(DS.Radius.md)
            .overlay(
                RoundedRectangle(cornerRadius: DS.Radius.md)
                    .stroke(DS.Colors.cardBorder, lineWidth: 1)
            )
        }
        .buttonStyle(ZenButtonStyle())
    }

    private var todayChip: some View {
        HStack(spacing: DS.Spacing.xxs) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 11))
                .foregroundStyle(DS.Colors.focus)
            Text("\(timerVM.completedSessionsToday) session\(timerVM.completedSessionsToday == 1 ? "" : "s") today")
                .font(DS.Typography.caption2)
                .foregroundStyle(DS.Colors.textTertiary)
        }
        .padding(.horizontal, DS.Spacing.sm)
        .padding(.vertical, DS.Spacing.xxs)
        .background(DS.Colors.focus.opacity(0.08))
        .cornerRadius(DS.Radius.pill)
    }

    // MARK: - Helpers

    private func startGlowAnimation() {
        withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
            glowPulse = true
        }
    }
}

// MARK: - Zen Button Style
struct ZenButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .opacity(configuration.isPressed ? 0.85 : 1.0)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Task Input Sheet
struct TaskInputSheet: View {
    @Binding var taskLabel: String
    @Environment(\.dismiss) private var dismiss
    @State private var inputText = ""

    // Common task tags for quick selection
    private let quickTags = ["Deep work", "Reading", "Writing", "Study", "Code", "Research"]

    var body: some View {
        NavigationStack {
            ZStack {
                DS.Colors.background.ignoresSafeArea()
                VStack(alignment: .leading, spacing: DS.Spacing.lg) {
                    TextField("e.g. Write project proposal", text: $inputText)
                        .font(DS.Typography.body)
                        .foregroundStyle(DS.Colors.textPrimary)
                        .padding(DS.Spacing.sm)
                        .background(DS.Colors.cardBg)
                        .cornerRadius(DS.Radius.md)
                        .overlay(
                            RoundedRectangle(cornerRadius: DS.Radius.md)
                                .stroke(DS.Colors.cardBorder, lineWidth: 1)
                        )
                        .submitLabel(.done)
                        .onSubmit { saveAndDismiss() }

                    // Quick tags
                    Text("Quick tags")
                        .font(DS.Typography.caption)
                        .foregroundStyle(DS.Colors.textTertiary)

                    FlowLayout(spacing: DS.Spacing.xs) {
                        ForEach(quickTags, id: \.self) { tag in
                            Button(tag) {
                                inputText = tag
                            }
                            .font(DS.Typography.caption)
                            .foregroundStyle(DS.Colors.textSecondary)
                            .padding(.horizontal, DS.Spacing.sm)
                            .padding(.vertical, DS.Spacing.xxs)
                            .background(DS.Colors.cardBg)
                            .cornerRadius(DS.Radius.pill)
                            .overlay(
                                Capsule()
                                    .stroke(DS.Colors.cardBorder, lineWidth: 1)
                            )
                            .buttonStyle(.plain)
                        }
                    }

                    Spacer()
                }
                .padding(DS.Spacing.lg)
            }
            .navigationTitle("What are you working on?")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(DS.Colors.background, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(DS.Colors.textSecondary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") { saveAndDismiss() }
                        .fontWeight(.medium)
                        .foregroundStyle(DS.Colors.focus)
                }
            }
        }
        .presentationDetents([.height(280)])
        .presentationBackground(DS.Colors.background)
        .onAppear { inputText = taskLabel }
        .preferredColorScheme(.dark)
    }

    private func saveAndDismiss() {
        taskLabel = inputText.trimmingCharacters(in: .whitespaces)
        dismiss()
    }
}

// MARK: - Flow Layout for quick tags
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 0
        var height: CGFloat = 0
        var rowWidth: CGFloat = 0
        var rowHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if rowWidth + size.width > width && rowWidth > 0 {
                height += rowHeight + spacing
                rowWidth = 0; rowHeight = 0
            }
            rowWidth += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        height += rowHeight
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX && x > bounds.minX {
                y += rowHeight + spacing
                x = bounds.minX; rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
