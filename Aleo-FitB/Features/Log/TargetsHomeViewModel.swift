import Foundation
import SwiftData
import Observation

@Observable
@MainActor
final class TargetsHomeViewModel {
    private let modelContext: ModelContext

    var trainingPlan: TrainingPlan?
    var workoutSessions: [WorkoutSession] = []
    var userPreferences: UserPreferences?

    // Computed properties
    var weeklyTargets: [MuscleCategory: (completed: Int, target: Int)] {
        guard let plan = trainingPlan else {
            return [
                .push: (completed: 0, target: 0),
                .pull: (completed: 0, target: 0),
                .legs: (completed: 0, target: 0)
            ]
        }

        // Calculate target sets per category based on training plan
        let setsPerWorkout = estimatedSetsPerWorkout(plan: plan)
        let weeklyTarget = setsPerWorkout * plan.workoutsPerWeek

        // Distribute targets across categories based on split
        let categoryTargets = distributeSetsAcrossCategories(
            totalSets: weeklyTarget,
            split: plan.split
        )

        // Calculate completed sets this week
        let completedSets = calculateCompletedSets()

        return [
            .push: (completed: completedSets[.push] ?? 0, target: categoryTargets[.push] ?? 0),
            .pull: (completed: completedSets[.pull] ?? 0, target: categoryTargets[.pull] ?? 0),
            .legs: (completed: completedSets[.legs] ?? 0, target: categoryTargets[.legs] ?? 0)
        ]
    }

    var overallProgress: Double {
        let targets = weeklyTargets
        let totalCompleted = targets.values.reduce(0) { $0 + $1.completed }
        let totalTarget = targets.values.reduce(0) { $0 + $1.target }

        guard totalTarget > 0 else { return 0 }
        return Double(totalCompleted) / Double(totalTarget)
    }

    var currentWeekDateRange: String {
        guard let prefs = userPreferences else { return "This Week" }

        let calendar = Calendar.current
        let now = Date()

        // Calculate week start based on user preference
        var components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now)
        components.weekday = prefs.weekStartDay
        guard let weekStart = calendar.date(from: components) else { return "This Week" }
        guard let weekEnd = calendar.date(byAdding: .day, value: 6, to: weekStart) else { return "This Week" }

        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return "\(formatter.string(from: weekStart)) - \(formatter.string(from: weekEnd))"
    }

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetchData() {
        fetchTrainingPlan()
        fetchUserPreferences()
        fetchThisWeekWorkouts()
    }

    private func fetchTrainingPlan() {
        let descriptor = FetchDescriptor<TrainingPlan>(
            sortBy: [SortDescriptor(\.updatedAt, order: .reverse)]
        )
        trainingPlan = try? modelContext.fetch(descriptor).first
    }

    private func fetchUserPreferences() {
        let descriptor = FetchDescriptor<UserPreferences>()
        userPreferences = try? modelContext.fetch(descriptor).first
    }

    private func fetchThisWeekWorkouts() {
        guard let prefs = userPreferences else { return }

        let calendar = Calendar.current
        let now = Date()

        var components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now)
        components.weekday = prefs.weekStartDay
        guard let weekStart = calendar.date(from: components) else { return }
        guard let weekEnd = calendar.date(byAdding: .day, value: 7, to: weekStart) else { return }

        let descriptor = FetchDescriptor<WorkoutSession>()
        let allSessions = (try? modelContext.fetch(descriptor)) ?? []
        workoutSessions = allSessions.filter { session in
            session.status == .completed &&
            (session.completedAt ?? session.createdAt) >= weekStart &&
            (session.completedAt ?? session.createdAt) < weekEnd
        }
    }

    private func estimatedSetsPerWorkout(plan: TrainingPlan) -> Int {
        // Estimate based on experience level and duration
        switch plan.experienceLevel {
        case .beginner:
            return 12 // ~3-4 exercises x 3 sets
        case .intermediate:
            return 18 // ~4-5 exercises x 3-4 sets
        case .advanced:
            return 24 // ~5-6 exercises x 4 sets
        }
    }

    private func distributeSetsAcrossCategories(totalSets: Int, split: TrainingSplit) -> [MuscleCategory: Int] {
        switch split {
        case .abcSplit:
            // A/B/C: Back+Bi, Chest+Shoulders+Tri, Legs
            let setsPerCategory = totalSets / 3
            return [
                .push: setsPerCategory,
                .pull: setsPerCategory,
                .legs: setsPerCategory
            ]

        case .fullBody:
            // Equal distribution
            let setsPerCategory = totalSets / 3
            return [
                .push: setsPerCategory,
                .pull: setsPerCategory,
                .legs: setsPerCategory
            ]

        case .upperLower:
            // 2:2:2 ratio (upper is split between push/pull)
            let upperSets = (totalSets * 2) / 3
            let legsSets = totalSets / 3
            return [
                .push: upperSets / 2,
                .pull: upperSets / 2,
                .legs: legsSets
            ]

        case .pushPullLegs:
            // Equal distribution across 3 days
            let setsPerCategory = totalSets / 3
            return [
                .push: setsPerCategory,
                .pull: setsPerCategory,
                .legs: setsPerCategory
            ]

        case .custom:
            // Default to equal distribution
            let setsPerCategory = totalSets / 3
            return [
                .push: setsPerCategory,
                .pull: setsPerCategory,
                .legs: setsPerCategory
            ]
        }
    }

    private func calculateCompletedSets() -> [MuscleCategory: Int] {
        var categorySets: [MuscleCategory: Int] = [
            .push: 0,
            .pull: 0,
            .legs: 0
        ]

        for session in workoutSessions {
            for exercise in session.exerciseLogs {
                // Count completed sets for each muscle
                let completedSetCount = exercise.sets.filter { $0.isCompleted }.count

                // Add to each muscle's category
                for muscle in exercise.targetMuscles {
                    let category = muscle.category
                    categorySets[category, default: 0] += completedSetCount
                }
            }
        }

        // Average across muscles to avoid double-counting compound exercises
        // For simplicity, we'll use the raw counts
        return categorySets
    }
}
