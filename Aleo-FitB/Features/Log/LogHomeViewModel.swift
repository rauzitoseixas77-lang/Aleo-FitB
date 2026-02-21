import Foundation
import SwiftData
import Observation

@Observable
@MainActor
final class LogHomeViewModel {
    private let modelContext: ModelContext

    var workoutSessions: [WorkoutSession] = []
    var userPreferences: UserPreferences?
    var earnedMilestones: [Milestone] = []

    var showWeeklyReport = true

    // Computed properties
    var totalWorkoutCount: Int {
        workoutSessions.filter { $0.status == .completed }.count
    }

    var earnedMilestoneCount: Int {
        earnedMilestones.count
    }

    var currentStreak: Int {
        guard let prefs = userPreferences else { return 0 }
        let completedSessions = workoutSessions.filter { $0.status == .completed }
        return StreakCalculator.currentStreak(
            sessions: completedSessions,
            weeklyGoal: prefs.weeklyWorkoutGoal,
            weekStartDay: prefs.weekStartDay
        )
    }

    var weeklyGoalProgress: (completed: Int, goal: Int) {
        guard let prefs = userPreferences else { return (0, 4) }
        let completedSessions = workoutSessions.filter { $0.status == .completed }
        let thisWeekWorkouts = StreakCalculator.workoutsInWeek(
            sessions: completedSessions,
            weekStartDay: prefs.weekStartDay,
            containing: Date()
        )
        return (thisWeekWorkouts.count, prefs.weeklyWorkoutGoal)
    }

    var currentWeekData: [(date: Date, duration: Int)] {
        guard let prefs = userPreferences else { return [] }
        let completedSessions = workoutSessions.filter { $0.status == .completed }
        return StreakCalculator.currentWeekData(
            sessions: completedSessions,
            weekStartDay: prefs.weekStartDay
        )
    }

    var displayName: String {
        userPreferences?.displayName ?? "Athlete"
    }

    var completedWorkouts: [WorkoutSession] {
        workoutSessions
            .filter { $0.status == .completed }
            .sorted { ($0.completedAt ?? $0.createdAt) > ($1.completedAt ?? $1.createdAt) }
    }

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetchData() {
        fetchWorkoutSessions()
        fetchUserPreferences()
        fetchMilestones()
        checkMilestones()
    }

    private func fetchWorkoutSessions() {
        let descriptor = FetchDescriptor<WorkoutSession>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        workoutSessions = (try? modelContext.fetch(descriptor)) ?? []
    }

    private func fetchUserPreferences() {
        let descriptor = FetchDescriptor<UserPreferences>()
        userPreferences = try? modelContext.fetch(descriptor).first
    }

    private func fetchMilestones() {
        let descriptor = FetchDescriptor<Milestone>(
            predicate: #Predicate { $0.isEarned == true },
            sortBy: [SortDescriptor(\.earnedAt, order: .reverse)]
        )
        earnedMilestones = (try? modelContext.fetch(descriptor)) ?? []
    }

    private func checkMilestones() {
        try? MilestoneChecker.checkAndAward(context: modelContext)
        fetchMilestones()
    }

    func dismissWeeklyReport() {
        showWeeklyReport = false
    }
}
