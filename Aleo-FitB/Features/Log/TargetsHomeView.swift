import SwiftUI
import SwiftData

struct TargetsHomeView: View {
    @Environment(AppContainer.self) private var container
    @State private var viewModel: TargetsHomeViewModel?

    var body: some View {
        NavigationStack {
            ZStack {
                AleoTheme.background.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: AleoTheme.spacingLG) {
                        if let vm = viewModel {
                            // Header
                            headerSection(vm: vm)

                            // Overall Progress Circle
                            overallProgressSection(vm: vm)

                            // Category Cards
                            categoryCardsSection(vm: vm)

                            // Info Section
                            infoSection
                        }
                    }
                    .padding(AleoTheme.spacingMD)
                }
            }
            .navigationTitle("Targets")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                if viewModel == nil {
                    viewModel = TargetsHomeViewModel(modelContext: container.modelContainer.mainContext)
                }
                viewModel?.fetchData()
            }
        }
    }

    @ViewBuilder
    private func headerSection(vm: TargetsHomeViewModel) -> some View {
        VStack(spacing: AleoTheme.spacingSM) {
            Text("Weekly Set Targets")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(AleoTheme.textPrimary)

            Text(vm.currentWeekDateRange)
                .font(AleoTheme.subheadlineFont)
                .foregroundStyle(AleoTheme.textSecondary)
        }
        .padding(.vertical, AleoTheme.spacingMD)
    }

    @ViewBuilder
    private func overallProgressSection(vm: TargetsHomeViewModel) -> some View {
        AleoCard {
            VStack(spacing: AleoTheme.spacingMD) {
                Text("Overall Progress")
                    .font(AleoTheme.headlineFont)
                    .foregroundStyle(AleoTheme.textSecondary)

                // Circular progress indicator
                ZStack {
                    // Background circle
                    Circle()
                        .stroke(AleoTheme.surfaceElevated, lineWidth: 12)
                        .frame(width: 150, height: 150)

                    // Progress circle
                    Circle()
                        .trim(from: 0, to: vm.overallProgress)
                        .stroke(
                            AleoTheme.primaryOrange,
                            style: StrokeStyle(lineWidth: 12, lineCap: .round)
                        )
                        .frame(width: 150, height: 150)
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut(duration: 0.5), value: vm.overallProgress)

                    // Percentage text
                    VStack(spacing: AleoTheme.spacingXS) {
                        Text("\(Int(vm.overallProgress * 100))%")
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .foregroundStyle(AleoTheme.textPrimary)

                        Text("Complete")
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textSecondary)
                    }
                }
                .padding(AleoTheme.spacingLG)
            }
        }
    }

    @ViewBuilder
    private func categoryCardsSection(vm: TargetsHomeViewModel) -> some View {
        VStack(spacing: AleoTheme.spacingMD) {
            categoryCard(
                title: "Push Muscles",
                category: .push,
                data: vm.weeklyTargets[.push] ?? (completed: 0, target: 0),
                color: AleoTheme.primaryOrange
            )

            categoryCard(
                title: "Pull Muscles",
                category: .pull,
                data: vm.weeklyTargets[.pull] ?? (completed: 0, target: 0),
                color: AleoTheme.secondaryTeal
            )

            categoryCard(
                title: "Leg Muscles",
                category: .legs,
                data: vm.weeklyTargets[.legs] ?? (completed: 0, target: 0),
                color: AleoTheme.warning
            )
        }
    }

    @ViewBuilder
    private func categoryCard(
        title: String,
        category: MuscleCategory,
        data: (completed: Int, target: Int),
        color: Color
    ) -> some View {
        AleoCard {
            VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: AleoTheme.spacingXS) {
                        Text(title)
                            .font(AleoTheme.headlineFont)
                            .foregroundStyle(AleoTheme.textPrimary)

                        Text("\(data.completed) / \(data.target) Sets")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundStyle(color)
                    }

                    Spacer()

                    // Remaining sets
                    VStack(alignment: .trailing, spacing: AleoTheme.spacingXS) {
                        let remaining = max(0, data.target - data.completed)
                        Text("\(remaining)")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundStyle(AleoTheme.textSecondary)

                        Text("to go")
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textTertiary)
                    }
                }

                // Progress bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        // Background
                        RoundedRectangle(cornerRadius: 4)
                            .fill(AleoTheme.surfaceElevated)
                            .frame(height: 8)

                        // Progress
                        RoundedRectangle(cornerRadius: 4)
                            .fill(color)
                            .frame(
                                width: progressWidth(
                                    completed: data.completed,
                                    target: data.target,
                                    totalWidth: geometry.size.width
                                ),
                                height: 8
                            )
                            .animation(.easeInOut(duration: 0.3), value: data.completed)
                    }
                }
                .frame(height: 8)

                // Muscle groups in category
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: AleoTheme.spacingSM) {
                        ForEach(muscleGroupsForCategory(category), id: \.self) { muscle in
                            MuscleChip(name: muscle.displayName, color: color)
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var infoSection: some View {
        AleoCard {
            VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
                HStack {
                    Image(systemName: "info.circle.fill")
                        .foregroundStyle(AleoTheme.primaryOrange)
                    Text("About Targets")
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(AleoTheme.textPrimary)
                }

                Text("Weekly set targets are calculated based on your training plan, experience level, and workout frequency. Complete your target sets each week for optimal progress.")
                    .font(AleoTheme.bodyFont)
                    .foregroundStyle(AleoTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func progressWidth(completed: Int, target: Int, totalWidth: CGFloat) -> CGFloat {
        guard target > 0 else { return 0 }
        let progress = min(Double(completed) / Double(target), 1.0)
        return totalWidth * progress
    }

    private func muscleGroupsForCategory(_ category: MuscleCategory) -> [MuscleGroup] {
        MuscleGroup.allCases.filter { $0.category == category }
    }
}
