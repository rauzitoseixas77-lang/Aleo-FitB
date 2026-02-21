import SwiftUI
import SwiftData

struct LogHomeView: View {
    @Environment(AppContainer.self) private var container
    @State private var viewModel: LogHomeViewModel?

    var body: some View {
        NavigationStack {
            ZStack {
                AleoTheme.background.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: AleoTheme.spacingLG) {
                        if let vm = viewModel {
                            // Profile Header
                            profileHeader(vm: vm)

                            // Stats Grid
                            statsGrid(vm: vm)

                            // Weekly Report Banner
                            if vm.showWeeklyReport {
                                weeklyReportBanner(vm: vm)
                            }

                            // Calendar Section
                            calendarSection(vm: vm)

                            // Past Workouts Section
                            pastWorkoutsSection(vm: vm)
                        }
                    }
                    .padding(AleoTheme.spacingMD)
                }
            }
            .onAppear {
                if viewModel == nil {
                    viewModel = LogHomeViewModel(modelContext: container.modelContainer.mainContext)
                }
                viewModel?.fetchData()
            }
        }
    }

    @ViewBuilder
    private func profileHeader(vm: LogHomeViewModel) -> some View {
        VStack(spacing: AleoTheme.spacingSM) {
            HStack {
                Spacer()
                NavigationLink(destination: SettingsHomeView()) {
                    Image(systemName: "gearshape.fill")
                        .font(.title2)
                        .foregroundStyle(AleoTheme.textSecondary)
                }
            }

            Text(vm.displayName)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(AleoTheme.textPrimary)
        }
    }

    @ViewBuilder
    private func statsGrid(vm: LogHomeViewModel) -> some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: AleoTheme.spacingMD) {
            // Workouts stat
            AleoCard {
                StatBadge(
                    label: "Workouts",
                    value: "\(vm.totalWorkoutCount)"
                )
            }

            // Milestones stat
            NavigationLink(destination: MilestonesView()) {
                AleoCard {
                    VStack(spacing: AleoTheme.spacingXS) {
                        Text("Milestones")
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textTertiary)
                            .textCase(.uppercase)

                        HStack(spacing: AleoTheme.spacingXS) {
                            ForEach(0..<min(3, vm.earnedMilestoneCount), id: \.self) { _ in
                                Image(systemName: "trophy.fill")
                                    .foregroundStyle(AleoTheme.primaryOrange)
                            }
                            if vm.earnedMilestoneCount > 3 {
                                Text("+\(vm.earnedMilestoneCount - 3)")
                                    .font(AleoTheme.headlineFont)
                                    .foregroundStyle(AleoTheme.textSecondary)
                            } else if vm.earnedMilestoneCount == 0 {
                                Text("0")
                                    .font(AleoTheme.statFont)
                                    .foregroundStyle(AleoTheme.textPrimary)
                            }
                        }
                    }
                }
            }

            // Weekly Goal stat
            AleoCard {
                VStack(spacing: AleoTheme.spacingXS) {
                    Text("Weekly Goal")
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textTertiary)
                        .textCase(.uppercase)
                    Text("\(vm.weeklyGoalProgress.completed)/\(vm.weeklyGoalProgress.goal)")
                        .font(AleoTheme.statFont)
                        .foregroundStyle(AleoTheme.textPrimary)
                    Text("days")
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textTertiary)
                }
            }

            // Streak stat
            AleoCard {
                StatBadge(
                    label: "Streak",
                    value: "\(vm.currentStreak)"
                )
                Text("weeks")
                    .font(AleoTheme.captionFont)
                    .foregroundStyle(AleoTheme.textTertiary)
                    .offset(y: -AleoTheme.spacingSM)
            }
        }
    }

    @ViewBuilder
    private func weeklyReportBanner(vm: LogHomeViewModel) -> some View {
        DismissableBanner(
            title: "Weekly Workout Report",
            message: "See your progress and insights from this week",
            actionTitle: "View Report",
            onAction: {
                // Navigate to weekly report
            },
            onDismiss: {
                vm.dismissWeeklyReport()
            }
        )
    }

    @ViewBuilder
    private func calendarSection(vm: LogHomeViewModel) -> some View {
        VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
            HStack {
                Text("Calendar")
                    .font(AleoTheme.titleFont.weight(.bold))
                    .foregroundStyle(AleoTheme.textPrimary)

                Spacer()

                Text(currentMonthName())
                    .font(AleoTheme.subheadlineFont)
                    .foregroundStyle(AleoTheme.textSecondary)
            }

            AleoCard {
                VStack(spacing: AleoTheme.spacingMD) {
                    // Week header
                    HStack {
                        ForEach(["SU", "MO", "TU", "WE", "TH", "FR", "SA"], id: \.self) { day in
                            Text(day)
                                .font(AleoTheme.captionFont)
                                .foregroundStyle(AleoTheme.textTertiary)
                                .frame(maxWidth: .infinity)
                        }
                    }

                    // Week days with workouts
                    HStack(spacing: AleoTheme.spacingSM) {
                        ForEach(vm.currentWeekData, id: \.date) { dayData in
                            VStack(spacing: AleoTheme.spacingXS) {
                                Text(dayNumber(from: dayData.date))
                                    .font(AleoTheme.subheadlineFont)
                                    .foregroundStyle(AleoTheme.textPrimary)

                                if dayData.duration > 0 {
                                    Text(formatDuration(dayData.duration))
                                        .font(.system(size: 10))
                                        .foregroundStyle(AleoTheme.primaryOrange)
                                } else {
                                    Text("-")
                                        .font(.system(size: 10))
                                        .foregroundStyle(AleoTheme.textTertiary)
                                }
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func pastWorkoutsSection(vm: LogHomeViewModel) -> some View {
        VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
            HStack {
                Text("Past Workouts")
                    .font(AleoTheme.titleFont.weight(.bold))
                    .foregroundStyle(AleoTheme.textPrimary)

                Spacer()

                Button {
                    // Add workout action
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundStyle(AleoTheme.primaryOrange)
                }
            }

            if vm.completedWorkouts.isEmpty {
                AleoCard {
                    VStack(spacing: AleoTheme.spacingSM) {
                        Image(systemName: "figure.strengthtraining.traditional")
                            .font(.system(size: 48))
                            .foregroundStyle(AleoTheme.textTertiary)
                        Text("No workouts yet")
                            .font(AleoTheme.headlineFont)
                            .foregroundStyle(AleoTheme.textSecondary)
                        Text("Start your fitness journey today!")
                            .font(AleoTheme.bodyFont)
                            .foregroundStyle(AleoTheme.textTertiary)
                    }
                    .padding(AleoTheme.spacingLG)
                }
            } else {
                VStack(spacing: 0) {
                    ForEach(vm.completedWorkouts) { workout in
                        NavigationLink(destination: WorkoutHistoryDetailView(workout: workout)) {
                            WorkoutHistoryRow(workout: workout)
                        }
                        .buttonStyle(.plain)

                        if workout.id != vm.completedWorkouts.last?.id {
                            Divider()
                                .background(AleoTheme.surfaceElevated)
                        }
                    }
                }
                .padding(.horizontal, AleoTheme.spacingMD)
                .background(AleoTheme.surface)
                .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))
            }
        }
    }

    private func currentMonthName() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM"
        return formatter.string(from: Date())
    }

    private func dayNumber(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }

    private func formatDuration(_ seconds: Int) -> String {
        let minutes = seconds / 60
        return "\(minutes)m"
    }
}
