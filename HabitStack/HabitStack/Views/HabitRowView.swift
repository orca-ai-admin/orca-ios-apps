import SwiftUI
import SwiftData

// MARK: - Habit Row
// One-tap completion with satisfying animation + haptic.
// Shows icon, name, streak counter with numericText transition.

struct HabitRowView: View {
    @Bindable var habit: Habit
    var onToggle: () -> Void

    @State private var isAnimating = false

    private var isCompleted: Bool { habit.isCompletedToday }

    var body: some View {
        HStack(spacing: DS.Spacing.md) {
            // Icon
            ZStack {
                Circle()
                    .fill(habit.color.opacity(isCompleted ? 0.25 : 0.12))
                    .frame(width: 44, height: 44)
                Image(systemName: habit.iconName)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(isCompleted ? habit.color : DS.Colors.textSecondary)
                    .scaleEffect(isAnimating ? 1.25 : 1.0)
            }
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isAnimating)

            // Name + streak
            VStack(alignment: .leading, spacing: 2) {
                Text(habit.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(isCompleted ? DS.Colors.textPrimary : DS.Colors.textPrimary)

                HStack(spacing: 4) {
                    if habit.currentStreak > 0 {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 11))
                            .foregroundStyle(DS.Colors.warning)
                        Text("\(habit.currentStreak)")
                            .font(DS.Typography.streakSmall)
                            .foregroundStyle(DS.Colors.warning)
                            .contentTransition(.numericText())
                            .animation(.spring(response: 0.3), value: habit.currentStreak)
                        Text("day streak")
                            .font(.system(size: 12))
                            .foregroundStyle(DS.Colors.textMuted)
                    } else {
                        Text(habit.frequency.displayName)
                            .font(.system(size: 12))
                            .foregroundStyle(DS.Colors.textMuted)
                    }
                }
            }

            Spacer()

            // Completion button
            CompletionButton(isCompleted: isCompleted) {
                handleTap()
            }
        }
        .padding(DS.Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: DS.Radius.lg)
                .fill(isCompleted
                      ? habit.color.opacity(0.08)
                      : DS.Colors.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.lg)
                .stroke(
                    isCompleted ? habit.color.opacity(0.3) : DS.Colors.border,
                    lineWidth: 1
                )
        )
    }

    private func handleTap() {
        Haptics.impact(.medium)
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            isAnimating = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation { isAnimating = false }
        }
        onToggle()
    }
}

// MARK: - Completion Button
struct CompletionButton: View {
    let isCompleted: Bool
    let action: () -> Void

    @State private var scale: CGFloat = 1

    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.2, dampingFraction: 0.5)) {
                scale = 0.85
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    scale = 1
                }
            }
            action()
        }) {
            ZStack {
                Circle()
                    .fill(isCompleted ? DS.Colors.success : Color.clear)
                    .frame(width: 32, height: 32)
                Circle()
                    .stroke(isCompleted ? DS.Colors.success : DS.Colors.border, lineWidth: 2)
                    .frame(width: 32, height: 32)
                if isCompleted {
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.white)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .scaleEffect(scale)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isCompleted)
        }
        .buttonStyle(.plain)
    }
}
