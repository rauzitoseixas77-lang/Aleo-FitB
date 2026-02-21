import SwiftUI
import SwiftData

struct MilestonesView: View {
    @Environment(AppContainer.self) private var container
    @State private var milestones: [Milestone] = []

    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        ZStack {
            AleoTheme.background.ignoresSafeArea()

            ScrollView {
                VStack(spacing: AleoTheme.spacingLG) {
                    // Header
                    VStack(spacing: AleoTheme.spacingSM) {
                        Image(systemName: "trophy.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(AleoTheme.primaryOrange)

                        Text("Milestones")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundStyle(AleoTheme.textPrimary)

                        Text("\(earnedCount) of \(milestones.count) earned")
                            .font(AleoTheme.subheadlineFont)
                            .foregroundStyle(AleoTheme.textSecondary)
                    }
                    .padding(AleoTheme.spacingMD)

                    // Milestones Grid
                    LazyVGrid(columns: columns, spacing: AleoTheme.spacingMD) {
                        ForEach(milestones) { milestone in
                            milestoneCard(milestone)
                        }
                    }
                    .padding(.horizontal, AleoTheme.spacingMD)
                }
                .padding(.vertical, AleoTheme.spacingMD)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            fetchMilestones()
        }
    }

    @ViewBuilder
    private func milestoneCard(_ milestone: Milestone) -> some View {
        AleoCard {
            VStack(spacing: AleoTheme.spacingMD) {
                // Icon
                ZStack {
                    Circle()
                        .fill(milestone.isEarned ? AleoTheme.primaryOrange.opacity(0.2) : AleoTheme.surfaceElevated)
                        .frame(width: 60, height: 60)

                    Image(systemName: milestone.iconName)
                        .font(.system(size: 28))
                        .foregroundStyle(milestone.isEarned ? AleoTheme.primaryOrange : AleoTheme.textTertiary)
                }

                // Title
                Text(milestone.title)
                    .font(AleoTheme.headlineFont)
                    .foregroundStyle(milestone.isEarned ? AleoTheme.textPrimary : AleoTheme.textTertiary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)

                // Description
                Text(milestone.milestoneDescription)
                    .font(AleoTheme.captionFont)
                    .foregroundStyle(AleoTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .minimumScaleFactor(0.8)

                // Earned date or threshold
                if milestone.isEarned {
                    if let earnedDate = milestone.earnedAt {
                        Text(formatEarnedDate(earnedDate))
                            .font(.system(size: 10))
                            .foregroundStyle(AleoTheme.success)
                    }
                } else {
                    HStack(spacing: AleoTheme.spacingXS) {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 10))
                        Text(thresholdText(milestone))
                            .font(.system(size: 10))
                    }
                    .foregroundStyle(AleoTheme.textTertiary)
                }
            }
            .frame(maxWidth: .infinity)
            .opacity(milestone.isEarned ? 1.0 : 0.6)
        }
    }

    private var earnedCount: Int {
        milestones.filter { $0.isEarned }.count
    }

    private func fetchMilestones() {
        var descriptor = FetchDescriptor<Milestone>()
        descriptor.sortBy = [
            SortDescriptor(\.threshold)
        ]
        milestones = (try? container.modelContainer.mainContext.fetch(descriptor)) ?? []
        milestones.sort { ($0.isEarned ? 0 : 1) < ($1.isEarned ? 0 : 1) }
    }

    private func formatEarnedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return "Earned \(formatter.string(from: date))"
    }

    private func thresholdText(_ milestone: Milestone) -> String {
        let threshold = Int(milestone.threshold)
        switch milestone.type {
        case .workoutCount:
            return "\(threshold) workouts"
        case .totalVolume:
            return "\(threshold) kg"
        case .totalCalories:
            return "\(threshold) kcal"
        case .streakWeeks:
            return "\(threshold) weeks"
        case .personalRecord:
            return "New PR"
        }
    }
}
