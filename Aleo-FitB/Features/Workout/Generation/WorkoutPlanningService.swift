import Foundation
import SwiftData

struct WorkoutPlanningContext {
    let plan: TrainingPlan
    let preferences: UserPreferences
    let equipment: EquipmentProfile
    let exerciseIndex: [String: Exercise]
    let snapshotByExerciseId: [String: ExerciseProgressSnapshot]
    let recentCompletedSessions: [WorkoutSession]
}

@MainActor
final class WorkoutPlanningRepository {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetchOrCreateTrainingPlan() throws -> TrainingPlan {
        let descriptor = FetchDescriptor<TrainingPlan>()
        let plans = try modelContext.fetch(descriptor)
        if let plan = plans.first {
            return plan
        }

        let created = TrainingPlan()
        modelContext.insert(created)
        try modelContext.save()
        return created
    }

    func fetchOrCreateUserPreferences() throws -> UserPreferences {
        let descriptor = FetchDescriptor<UserPreferences>()
        let values = try modelContext.fetch(descriptor)
        if let preferences = values.first {
            return preferences
        }

        let created = UserPreferences()
        modelContext.insert(created)
        try modelContext.save()
        return created
    }

    func fetchOrCreateEquipmentProfile() throws -> EquipmentProfile {
        let descriptor = FetchDescriptor<EquipmentProfile>()
        let values = try modelContext.fetch(descriptor)
        if let equipment = values.first {
            return equipment
        }

        let created = EquipmentProfile()
        modelContext.insert(created)
        try modelContext.save()
        return created
    }

    func fetchTemplates(for split: TrainingSplit) throws -> [SavedWorkout] {
        let descriptor = FetchDescriptor<SavedWorkout>()
        let allWorkouts = try modelContext.fetch(descriptor)
        return allWorkouts.filter { $0.isOnDemand && $0.splitType == split }
    }

    func fetchRecentCompletedSessions(limit: Int = 20) -> [WorkoutSession] {
        let descriptor = FetchDescriptor<WorkoutSession>(
            sortBy: [SortDescriptor(\.completedAt, order: .reverse)]
        )
        let sessions = (try? modelContext.fetch(descriptor)) ?? []
        return Array(sessions.filter { $0.status == .completed }.prefix(limit))
    }

    func fetchExerciseIndex() throws -> [String: Exercise] {
        let descriptor = FetchDescriptor<Exercise>()
        let exercises = try modelContext.fetch(descriptor)
        return Dictionary(exercises.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
    }

    func fetchExerciseProgressByExerciseId() -> [String: ExerciseProgressSnapshot] {
        let descriptor = FetchDescriptor<ExerciseProgressSnapshot>()
        let snapshots = (try? modelContext.fetch(descriptor)) ?? []
        return Dictionary(snapshots.map { ($0.exerciseId, $0) }, uniquingKeysWith: { first, _ in first })
    }
}

@MainActor
final class WorkoutPlanningService {
    private let repository: WorkoutPlanningRepository

    init(repository: WorkoutPlanningRepository) {
        self.repository = repository
    }

    func loadContext() throws -> WorkoutPlanningContext {
        let plan = try repository.fetchOrCreateTrainingPlan()
        let preferences = try repository.fetchOrCreateUserPreferences()
        let equipment = try repository.fetchOrCreateEquipmentProfile()
        let exerciseIndex = try repository.fetchExerciseIndex()
        let snapshots = repository.fetchExerciseProgressByExerciseId()
        let recentSessions = repository.fetchRecentCompletedSessions()

        return WorkoutPlanningContext(
            plan: plan,
            preferences: preferences,
            equipment: equipment,
            exerciseIndex: exerciseIndex,
            snapshotByExerciseId: snapshots,
            recentCompletedSessions: recentSessions
        )
    }

    func fetchTemplates(for split: TrainingSplit) throws -> [SavedWorkout] {
        try repository.fetchTemplates(for: split)
    }

    func determineNextRotationIndex(
        templates: [SavedWorkout],
        recentSessions: [WorkoutSession]
    ) -> Int {
        let sorted = templates.sorted { $0.rotationIndex < $1.rotationIndex }
        let templateNames = sorted.map { $0.name }

        for session in recentSessions {
            if let matchIndex = templateNames.firstIndex(where: { session.name.contains($0) || $0.contains(session.name) }) {
                return sorted[(matchIndex + 1) % sorted.count].rotationIndex
            }
        }

        return sorted.first?.rotationIndex ?? 0
    }
}
