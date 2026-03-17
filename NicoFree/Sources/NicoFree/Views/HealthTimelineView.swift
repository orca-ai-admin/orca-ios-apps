import SwiftUI
import SwiftData

// MARK: - Health Timeline — body healing, gold glow for achieved, dimmed for upcoming
struct HealthTimelineView: View {
    @Query(filter: #Predicate<QuitSession> { $0.isActive == true })
    private var activeSessions: [QuitSession]
    @EnvironmentObject private var storeService: StoreService

    private var session: QuitSession? { activeSessions.first }
    private var elapsed: TimeInterval { session.map { Date().timeIntervalSince($0.quitDate) } ?? 0 }

    var body: some View {
        NavigationStack {
            ZStack {
                DS.Colors.appBackground.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        header
                            .padding(.horizontal, DS.Space.md)
                            .padding(.top, DS.Space.lg)
                            .padding(.bottom, DS.Space.md)

                        LazyVStack(spacing: 0) {
                            ForEach(Array(HealthMilestones.all.enumerated()), id: \.element.id) { idx, milestone in
                                MilestoneRow(
                                    milestone: milestone,
                                    elapsed: elapsed,
                                    isLast: idx == HealthMilestones.all.count - 1,
                                    isPro: storeService.isPro
                                )
                            }
                        }
                        .padding(.horizontal, DS.Space.md)
                        .padding(.bottom, DS.Space.xxl)
                    }
                }
            }
            .navigationTitle("Health Timeline")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private var header: some View {
        let achievedCount = HealthMilestones.all.filter { elapsed >= $0.timeInterval }.count
        let totalCount    = HealthMilestones.all.count

        VStack(alignment: .leading, spacing: DS.Space.sm) {
            Text("Your Body Is Healing")
                .font(DS.Fonts.title)
                .foregroundStyle(DS.Colors.textPrimary)
            HStack(spacing: DS.Space.xs) {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundStyle(DS.Colors.gold)
                Text("\(achievedCount) of \(totalCount) milestones unlocked")
                    .font(DS.Fonts.subhead)
                    .foregroundStyle(DS.Colors.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Milestone Row
private struct MilestoneRow: View {
    let milestone: HealthMilestone
    let elapsed: TimeInterval
    let isLast: Bool
    let isPro: Bool

    private var isAchieved: Bool { elapsed >= milestone.timeInterval }
    private var isLocked: Bool   { milestone.isProOnly && !isPro }

    var body: some View {
        HStack(alignment: .top, spacing: DS.Space.md) {
            // Timeline spine
            VStack(spacing: 0) {
                timelineDot
                if !isLast {
                    Rectangle()
                        .fill(isAchieved ? DS.Colors.gold.opacity(0.45) : DS.Colors.dimmed)
                        .frame(width: 2, height: 60)
                }
            }

            // Card
            milestoneCard
                .padding(.bottom, isLast ? 0 : DS.Space.sm)
        }
    }

    @ViewBuilder
    private var timelineDot: some View {
        ZStack {
            if isAchieved {
                Circle()
                    .fill(DS.Colors.goldGlow)
                    .frame(width: 38, height: 38)
                Circle()
                    .strokeBorder(DS.Colors.gold.opacity(0.55), lineWidth: 1.5)
                    .frame(width: 38, height: 38)
                Image(systemName: milestone.icon)
                    .font(.system(size: 14))
                    .foregroundStyle(DS.Colors.gold)
            } else {
                Circle()
                    .fill(DS.Colors.dimmed.opacity(0.5))
                    .frame(width: 38, height: 38)
                if isLocked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(DS.Colors.textMuted)
                } else {
                    Image(systemName: milestone.icon)
                        .font(.system(size: 14))
                        .foregroundStyle(DS.Colors.textMuted)
                        .opacity(0.35)
                }
            }
        }
        .frame(width: 38, height: 38)
    }

    @ViewBuilder
    private var milestoneCard: some View {
        VStack(alignment: .leading, spacing: DS.Space.xs) {
            HStack {
                Text(timeLabel)
                    .font(DS.Fonts.micro)
                    .foregroundStyle(isAchieved ? DS.Colors.gold : DS.Colors.textMuted)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(isAchieved ? DS.Colors.goldSubtle : DS.Colors.dimmed)
                    .clipShape(Capsule())
                Spacer()
                if isAchieved {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(DS.Colors.gold)
                }
            }

            Text(milestone.title)
                .font(DS.Fonts.subhead)
                .foregroundStyle(isAchieved ? DS.Colors.textPrimary : DS.Colors.textMuted)

            Text(isLocked ? "Unlock Pro to reveal this milestone" : milestone.description)
                .font(DS.Fonts.caption)
                .foregroundStyle(isAchieved ? DS.Colors.textSecondary : DS.Colors.textMuted)
                .blur(radius: isLocked ? 4 : 0)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(DS.Space.sm)
        .background(isAchieved ? DS.Colors.cardBackground : DS.Colors.cardBackground.opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.card))
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.card)
                .strokeBorder(
                    isAchieved ? DS.Colors.gold.opacity(0.55) : DS.Colors.goldBorder.opacity(0.3),
                    lineWidth: isAchieved ? 1.5 : 0.5
                )
        )
        .shadow(color: isAchieved ? DS.Colors.goldGlow : .clear, radius: 10, y: 3)
    }

    private var timeLabel: String {
        let t = milestone.timeInterval
        let mins  = Int(t / 60)
        let hours = Int(t / 3600)
        let days  = Int(t / 86400)
        let years = days / 365
        if years >= 1 { return years == 1 ? "1 year" : "\(years) years" }
        if days >= 1  { return days == 1 ? "1 day" : "\(days) days" }
        if hours >= 1 { return hours == 1 ? "1 hour" : "\(hours) hours" }
        return "\(mins) min"
    }
}
