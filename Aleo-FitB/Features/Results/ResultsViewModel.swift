import Foundation
import SwiftData
import SwiftUI

@Observable
@MainActor
final class ResultsViewModel {
    private let modelContext: ModelContext

    var workoutSessions: [WorkoutSession] = []
    var exerciseSnapshots: [ExerciseProgressSnapshot] = []

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func load() {
        loadWorkoutSessions()
        loadExerciseSnapshots()
    }

    private func loadWorkoutSessions() {
        let descriptor = FetchDescriptor<WorkoutSession>(
            sortBy: [SortDescriptor(\.completedAt, order: .reverse)]
        )
        do {
            workoutSessions = try modelContext.fetch(descriptor).filter { $0.status == .completed }
        } catch {
            print("Error fetching workout sessions: \(error)")
        }
    }

    private func loadExerciseSnapshots() {
        let descriptor = FetchDescriptor<ExerciseProgressSnapshot>(
            sortBy: [SortDescriptor(\.updatedAt, order: .reverse)]
        )
        do {
            exerciseSnapshots = try modelContext.fetch(descriptor)
        } catch {
            print("Error fetching exercise snapshots: \(error)")
        }
    }

    // MARK: - Strength Calculations

    var overallStrength: Int {
        let push = strengthScore(for: .push)
        let pull = strengthScore(for: .pull)
        let legs = strengthScore(for: .legs)

        // Weighted average
        let total = (push + pull + legs) / 3
        return Int(total)
    }

    func strengthScore(for category: MuscleCategory) -> Double {
        // Calculate strength score based on recent workout performance
        // Formula: sum of (max weight * reps) for exercises in category, normalized to 0-100

        let recentWorkouts = Array(workoutSessions.prefix(20)) // Last 20 workouts
        var totalStrength: Double = 0
        var exerciseCount = 0

        for session in recentWorkouts {
            for exerciseLog in session.exerciseLogs {
                // Check if exercise targets this category
                guard exerciseLog.targetMuscles.contains(where: { $0.category == category }) else {
                    continue
                }

                // Calculate max performance for this exercise
                let maxPerformance = exerciseLog.sets
                    .filter { $0.isCompleted }
                    .map { set -> Double in
                        let weight = set.weight ?? 0
                        let reps = Double(set.completedReps ?? 0)
                        return weight * reps
                    }
                    .max() ?? 0

                totalStrength += maxPerformance
                exerciseCount += 1
            }
        }

        guard exerciseCount > 0 else { return 0 }

        // Normalize to 0-100 scale
        // Average performance per exercise
        let avgPerformance = totalStrength / Double(exerciseCount)

        // Scale based on typical ranges (adjust these based on your app's data)
        // For example: 500 (weight * reps) = score of 50, 1000 = score of 75, 1500+ = score of 100
        let normalizedScore = min((avgPerformance / 1500) * 100, 100)

        return normalizedScore
    }

    enum TrendDirection {
        case up, down, neutral
    }

    func trend(for category: MuscleCategory) -> TrendDirection {
        // Compare last 4 weeks to previous 4 weeks
        let now = Date()
        let fourWeeksAgo = Calendar.current.date(byAdding: .weekOfYear, value: -4, to: now)!
        let eightWeeksAgo = Calendar.current.date(byAdding: .weekOfYear, value: -8, to: now)!

        let recentScore = averageStrength(for: category, from: fourWeeksAgo, to: now)
        let previousScore = averageStrength(for: category, from: eightWeeksAgo, to: fourWeeksAgo)

        let difference = recentScore - previousScore

        if difference > 5 {
            return .up
        } else if difference < -5 {
            return .down
        } else {
            return .neutral
        }
    }

    private func averageStrength(for category: MuscleCategory, from startDate: Date, to endDate: Date) -> Double {
        let relevantWorkouts = workoutSessions.filter { session in
            guard let completedAt = session.completedAt else { return false }
            return completedAt >= startDate && completedAt <= endDate
        }

        guard !relevantWorkouts.isEmpty else { return 0 }

        var totalStrength: Double = 0
        var exerciseCount = 0

        for session in relevantWorkouts {
            for exerciseLog in session.exerciseLogs {
                guard exerciseLog.targetMuscles.contains(where: { $0.category == category }) else {
                    continue
                }

                let maxPerformance = exerciseLog.sets
                    .filter { $0.isCompleted }
                    .map { set -> Double in
                        let weight = set.weight ?? 0
                        let reps = Double(set.completedReps ?? 0)
                        return weight * reps
                    }
                    .max() ?? 0

                totalStrength += maxPerformance
                exerciseCount += 1
            }
        }

        guard exerciseCount > 0 else { return 0 }
        return totalStrength / Double(exerciseCount)
    }

    // MARK: - Trend Data for Chart

    func weeklyStrengthData() -> [WeeklyStrength] {
        let calendar = Calendar.current
        let now = Date()

        var weeklyData: [WeeklyStrength] = []

        for weekOffset in (0..<12).reversed() {
            guard let weekStart = calendar.date(byAdding: .weekOfYear, value: -weekOffset - 1, to: now),
                  let weekEnd = calendar.date(byAdding: .weekOfYear, value: -weekOffset, to: now) else {
                continue
            }

            let workoutsInWeek = workoutSessions.filter { session in
                guard let completedAt = session.completedAt else { return false }
                return completedAt >= weekStart && completedAt < weekEnd
            }

            // Calculate average overall strength for this week
            var weekStrength: Double = 0
            if !workoutsInWeek.isEmpty {
                let pushAvg = averageStrength(for: .push, from: weekStart, to: weekEnd)
                let pullAvg = averageStrength(for: .pull, from: weekStart, to: weekEnd)
                let legsAvg = averageStrength(for: .legs, from: weekStart, to: weekEnd)

                weekStrength = (pushAvg + pullAvg + legsAvg) / 3
                // Normalize to 0-100
                weekStrength = min((weekStrength / 1500) * 100, 100)
            }

            let weekNumber = calendar.component(.weekOfYear, from: weekStart)
            weeklyData.append(WeeklyStrength(week: weekNumber, strength: weekStrength))
        }

        return weeklyData
    }

    var topProgressionExercises: [ExerciseProgressSnapshot] {
        exerciseSnapshots
    }
}

struct WeeklyStrength: Identifiable {
    let id = UUID()
    let week: Int
    let strength: Double
}

struct ExerciseVolumePoint: Identifiable {
    let id = UUID()
    let label: String
    let volume: Double
}

extension ResultsViewModel {
    func volumeData(for snapshot: ExerciseProgressSnapshot) -> [ExerciseVolumePoint] {
        [
            ExerciseVolumePoint(label: "Prev", volume: snapshot.previousSessionVolume),
            ExerciseVolumePoint(label: "Last", volume: snapshot.lastSessionVolume)
        ]
    }
}
