import Foundation
import SwiftData
import Testing
@testable import Aleo_FitB

@MainActor
@Suite("Workout Planning Tests")
struct WorkoutPlanningTests {
    @Test("Split rotation uses completed history in generator naming")
    func testGeneratorUsesHistoryForSplitRotation() async {
        let generator = WorkoutGenerator()
        let plan = TrainingPlan(split: .pushPullLegs)
        let equipment = EquipmentProfile(availableEquipment: [.bodyweight, .dumbbell, .barbell])
        let preferences = UserPreferences()
        let exercises = ExerciseSeeder.defaultExercises()

        let firstDraft = await generator.generate(
            plan: plan,
            equipment: equipment,
            recovery: [],
            history: [],
            preferences: preferences,
            exercises: exercises,
            seed: 42
        )

        let completedSession = WorkoutSession(name: "Completed Workout")
        completedSession.status = .completed
        completedSession.completedAt = Date()

        let secondDraft = await generator.generate(
            plan: plan,
            equipment: equipment,
            recovery: [],
            history: [completedSession],
            preferences: preferences,
            exercises: exercises,
            seed: 42
        )

        #expect(firstDraft.name == "Push Day")
        #expect(secondDraft.name == "Pull Day")
    }

    @Test("Auto-planning substitution picks first deterministic replacement")
    func testDeterministicEquipmentSubstitutionOrder() throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)
        context.insert(TrainingPlan())
        context.insert(UserPreferences())
        context.insert(EquipmentProfile(availableEquipment: [.dumbbell, .bodyweight]))

        let savedWorkout = SavedWorkout(
            name: "Test A",
            exercises: [
                SavedExercise(
                    exerciseId: "barbell_squat",
                    exerciseName: "Barbell Squat",
                    sets: 3,
                    reps: 8,
                    weight: 135,
                    equipment: .barbell
                )
            ],
            targetMuscles: [.quadriceps],
            estimatedDurationMinutes: 45
        )
        context.insert(savedWorkout)
        try context.save()

        let appContainer = AppContainer(modelContainer: container)
        let viewModel = WorkoutHomeViewModel(container: appContainer)
        viewModel.loadSavedWorkout(savedWorkout, mode: .exact)

        let resolvedName = viewModel.currentDraft?.exercises.first?.exerciseName
        #expect(resolvedName == "Goblet Squat")
    }

    private func makeInMemoryContainer() throws -> ModelContainer {
        let schema = Schema([
            TrainingPlan.self,
            UserPreferences.self,
            EquipmentProfile.self,
            Exercise.self,
            SavedWorkout.self,
            WorkoutSession.self,
            ExerciseLog.self,
            SetLog.self,
            ExerciseProgressSnapshot.self,
            RecoveryState.self,
            Milestone.self
        ])
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        return try ModelContainer(for: schema, configurations: [config])
    }
}
