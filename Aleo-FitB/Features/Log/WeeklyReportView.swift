import SwiftUI
import SwiftData

struct WeeklyReportView: View {
    @Environment(AppContainer.self) private var container
    @State private var currentWeekSessions: [WorkoutSession] = []
    @State private var previousWeekSessions: [WorkoutSession] = []

    private var dateRangeString: String {
        let calendar = Calendar.current
        let now = Date()
        guard let weekStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start else {
            return "This Week"
        }
        guard let weekEnd = calendar.date(byAdding: .day, value: 6, to: weekStart) else {
            return "This Week"
        }

        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return "\(formatter.string(from: weekStart)) - \(formatter.string(from: weekEnd))"
    }

    private var workoutCount: Int {
        currentWeekSessions.count
    }

    private var totalVolume: Double {
        currentWeekSessions.reduce(0) { $0 + $1.totalVolume }
    }

    private var totalDuration: Int {
        currentWeekSessions.reduce(0) { $0 + $1.totalDurationSeconds }
    }

    private var totalCalories: Double {
        currentWeekSessions.reduce(0) { $0 + $1.estimatedCalories }
    }

    private var volumeUnitLabel: String {
        // Use the unit from the most recent session, default to "lb"
        currentWeekSessions
            .sorted { ($0.completedAt ?? .distantPast) > ($1.completedAt ?? .distantPast) }
            .first?.volumeUnit ?? "lb"
    }

    private var muscleBreakdown: [(muscle: MuscleGroup, count: Int)] {
        var muscleCounts: [MuscleGroup: Int] = [:]

        for session in currentWeekSessions {
            for muscle in session.targetMuscles {
                muscleCounts[muscle, default: 0] += 1
            }
        }

        return muscleCounts
            .map { (muscle: $0.key, count: $0.value) }
            .sorted { $0.count > $1.count }
    }

    var body: some View {
        ZStack {
            AleoTheme.background.ignoresSafeArea()

            ScrollView {
                VStack(spacing: AleoTheme.spacingLG) {
                    // Header
                    headerSection

                    // Main Stats
                    statsGrid

                    // Muscle Groups Breakdown
                    muscleBreakdownSection

                    // Comparison to Previous Week
                    comparisonSection
                }
                .padding(AleoTheme.spacingMD)
            }
        }
        .navigationTitle("Weekly Report")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            fetchWeeklyData()
        }
    }

    @ViewBuilder
    private var headerSection: some View {
        VStack(spacing: AleoTheme.spacingSM) {
            Image(systemName: "chart.bar.fill")
                .font(.system(size: 48))
                .foregroundStyle(AleoTheme.primaryOrange)

            Text(dateRangeString)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundStyle(AleoTheme.textPrimary)
        }
        .padding(.vertical, AleoTheme.spacingMD)
    }

    @ViewBuilder
    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: AleoTheme.spacingMD) {
            AleoCard {
                StatBadge(
                    label: "Workouts",
                    value: "\(workoutCount)"
                )
            }

            AleoCard {
                VStack(spacing: AleoTheme.spacingXS) {
                    Text("Volume")
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textTertiary)
                        .textCase(.uppercase)
                    Text(String(format: "%.0f", totalVolume))
                        .font(AleoTheme.statFont)
                        .foregroundStyle(AleoTheme.textPrimary)
                    Text(volumeUnitLabel)
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textSecondary)
                }
            }

            AleoCard {
                VStack(spacing: AleoTheme.spacingXS) {
                    Text("Duration")
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textTertiary)
                        .textCase(.uppercase)
                    Text(formatDuration(totalDuration))
                        .font(AleoTheme.statFont)
                        .foregroundStyle(AleoTheme.textPrimary)
                }
            }

            AleoCard {
                VStack(spacing: AleoTheme.spacingXS) {
                    Text("Calories")
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textTertiary)
                        .textCase(.uppercase)
                    Text(String(format: "%.0f", totalCalories))
                        .font(AleoTheme.statFont)
                        .foregroundStyle(AleoTheme.textPrimary)
                }
            }
        }
    }

    @ViewBuilder
    private var muscleBreakdownSection: some View {
        VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
            Text("Muscle Groups Worked")
                .font(AleoTheme.titleFont.weight(.bold))
                .foregroundStyle(AleoTheme.textPrimary)

            if muscleBreakdown.isEmpty {
                AleoCard {
                    Text("No workouts this week")
                        .font(AleoTheme.bodyFont)
                        .foregroundStyle(AleoTheme.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(AleoTheme.spacingLG)
                }
            } else {
                AleoCard {
                    VStack(spacing: AleoTheme.spacingSM) {
                        ForEach(muscleBreakdown.prefix(8), id: \.muscle) { item in
                            HStack {
                                MuscleChip(name: item.muscle.displayName)
                                Spacer()
                                Text("\(item.count)x")
                                    .font(AleoTheme.subheadlineFont)
                                    .foregroundStyle(AleoTheme.textSecondary)
                            }
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var comparisonSection: some View {
        VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
            Text("vs. Last Week")
                .font(AleoTheme.titleFont.weight(.bold))
                .foregroundStyle(AleoTheme.textPrimary)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: AleoTheme.spacingMD) {
                comparisonCard(
                    label: "Workouts",
                    current: Double(workoutCount),
                    previous: Double(previousWeekSessions.count)
                )

                comparisonCard(
                    label: "Volume",
                    current: totalVolume,
                    previous: previousWeekSessions.reduce(0) { $0 + $1.totalVolume },
                    format: "%.0f"
                )
            }
        }
    }

    @ViewBuilder
    private func comparisonCard(label: String, current: Double, previous: Double, format: String = "%.0f") -> some View {
        AleoCard {
            VStack(spacing: AleoTheme.spacingSM) {
                Text(label)
                    .font(AleoTheme.captionFont)
                    .foregroundStyle(AleoTheme.textTertiary)
                    .textCase(.uppercase)

                Text(String(format: format, current))
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(AleoTheme.textPrimary)

                if previous > 0 {
                    let change = current - previous
                    let percentChange = (change / previous) * 100

                    HStack(spacing: AleoTheme.spacingXS) {
                        Image(systemName: change >= 0 ? "arrow.up.right" : "arrow.down.right")
                            .font(.caption)
                        Text(String(format: "%.0f%%", abs(percentChange)))
                            .font(AleoTheme.captionFont)
                    }
                    .foregroundStyle(change >= 0 ? AleoTheme.success : AleoTheme.destructive)
                } else {
                    Text("No data")
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textTertiary)
                }
            }
        }
    }

    private func fetchWeeklyData() {
        let calendar = Calendar.current
        let now = Date()

        let descriptor = FetchDescriptor<WorkoutSession>()
        let allSessions = (try? container.modelContainer.mainContext.fetch(descriptor)) ?? []
        let completed = allSessions.filter { $0.status == .completed }

        // Current week
        if let currentWeekInterval = calendar.dateInterval(of: .weekOfYear, for: now) {
            currentWeekSessions = completed.filter { session in
                let date = session.completedAt ?? session.createdAt
                return date >= currentWeekInterval.start && date < currentWeekInterval.end
            }
        }

        // Previous week
        if let previousWeekStart = calendar.date(byAdding: .weekOfYear, value: -1, to: now),
           let previousWeekInterval = calendar.dateInterval(of: .weekOfYear, for: previousWeekStart) {
            previousWeekSessions = completed.filter { session in
                let date = session.completedAt ?? session.createdAt
                return date >= previousWeekInterval.start && date < previousWeekInterval.end
            }
        }
    }

    private func formatDuration(_ seconds: Int) -> String {
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60

        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}
