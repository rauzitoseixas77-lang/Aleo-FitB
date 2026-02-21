import Foundation
import SwiftData
import SwiftUI

@Observable
@MainActor
final class RecoveryViewModel {
    private let modelContext: ModelContext
    private let recoveryCalculator: any RecoveryCalculating

    var recoveryStates: [RecoveryState] = []
    var workoutSessions: [WorkoutSession] = []

    init(modelContext: ModelContext, recoveryCalculator: any RecoveryCalculating) {
        self.modelContext = modelContext
        self.recoveryCalculator = recoveryCalculator
    }

    func load() {
        loadRecoveryStates()
        loadWorkoutSessions()
    }

    private func loadRecoveryStates() {
        let descriptor = FetchDescriptor<RecoveryState>(sortBy: [SortDescriptor(\.muscleGroup)])
        do {
            recoveryStates = try modelContext.fetch(descriptor)

            // Initialize missing muscle groups
            let existingMuscles = Set(recoveryStates.compactMap { $0.muscleGroupEnum })
            let allMuscles = Set(MuscleGroup.allCases)
            let missingMuscles = allMuscles.subtracting(existingMuscles)

            for muscle in missingMuscles {
                let newState = RecoveryState(muscleGroup: muscle)
                modelContext.insert(newState)
                recoveryStates.append(newState)
            }

            if !missingMuscles.isEmpty {
                modelContext.saveQuietly()
            }

        } catch {
            print("Error fetching recovery states: \(error)")
        }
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

    // MARK: - Computed Properties

    var daysSinceLastWorkout: Int {
        guard let lastWorkout = workoutSessions.first?.completedAt else {
            return 0
        }
        let days = Calendar.current.dateComponents([.day], from: lastWorkout, to: Date()).day ?? 0
        return max(0, days)
    }

    var freshMuscleGroupCount: Int {
        recoveryStates.filter { freshness(for: $0) > 70 }.count
    }

    func freshness(for state: RecoveryState) -> Double {
        guard let muscle = state.muscleGroupEnum else { return 100 }
        return recoveryCalculator.freshness(for: muscle, state: state, at: Date())
    }

    func freshnessColor(for state: RecoveryState) -> Color {
        let freshnessValue = freshness(for: state)
        return AleoTheme.freshnessColor(for: freshnessValue)
    }

    // MARK: - Grouped States

    func recoveryStates(for category: MuscleCategory) -> [RecoveryState] {
        recoveryStates.filter { state in
            guard let muscle = state.muscleGroupEnum else { return false }
            return muscle.category == category
        }
        .sorted { ($0.muscleGroupEnum?.displayName ?? "") < ($1.muscleGroupEnum?.displayName ?? "") }
    }

    // MARK: - Manual Adjustment

    func updateManualAdjustment(for state: RecoveryState, adjustment: Double) {
        state.manualAdjustment = adjustment
        state.updatedAt = Date()
        modelContext.saveQuietly()
    }
}
