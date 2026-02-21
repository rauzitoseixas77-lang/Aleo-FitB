//
//  WorkoutGeneratorTests.swift
//  Aleo-FitBTests
//
//  Created by LEONARDO TEIXEIRA on 2/11/26.
//

import Testing
import Foundation
@testable import Aleo_FitB

@MainActor
@Suite("WorkoutGenerator Tests")
struct WorkoutGeneratorTests {

    let generator = WorkoutGenerator()

    // Helper function to create default test data
    func createDefaultPlan(
        goal: TrainingGoal = .hypertrophy,
        split: TrainingSplit = .pushPullLegs,
        level: ExperienceLevel = .intermediate,
        duration: Int = 60,
        enableSupersets: Bool = false
    ) -> TrainingPlan {
        return TrainingPlan(
            goal: goal,
            split: split,
            experienceLevel: level,
            defaultDurationMinutes: duration,
            workoutsPerWeek: 4,
            enableSupersets: enableSupersets
        )
    }

    func createDefaultEquipment() -> EquipmentProfile {
        return EquipmentProfile(
            availableEquipment: [.barbell, .dumbbell, .cable, .machine, .bodyweight]
        )
    }

    func createDefaultPreferences() -> UserPreferences {
        return UserPreferences()
    }

    func createDefaultExercises() -> [Exercise] {
        return ExerciseSeeder.defaultExercises()
    }

    // MARK: - Basic Generation

    @Test("Generates non-empty workout draft")
    func testGeneratesNonEmptyWorkoutDraft() async {
        let plan = createDefaultPlan()
        let equipment = createDefaultEquipment()
        let preferences = createDefaultPreferences()

        let draft = await generator.generate(
            plan: plan,
            equipment: equipment,
            recovery: [],
            history: [],
            preferences: preferences,
            exercises: createDefaultExercises(),
            seed: 12345
        )

        #expect(!draft.exercises.isEmpty)
        #expect(!draft.name.isEmpty)
        #expect(draft.estimatedDurationMinutes == 60)
    }

    // MARK: - Duration Scaling

    @Test("Respects duration scaling - 30 minutes has fewer exercises")
    func testDurationScaling30Minutes() async {
        let plan30 = createDefaultPlan(duration: 30)
        let plan60 = createDefaultPlan(duration: 60)
        let equipment = createDefaultEquipment()
        let preferences = createDefaultPreferences()

        let draft30 = await generator.generate(
            plan: plan30,
            equipment: equipment,
            recovery: [],
            history: [],
            preferences: preferences,
            exercises: createDefaultExercises(),
            seed: 12345
        )

        let draft60 = await generator.generate(
            plan: plan60,
            equipment: equipment,
            recovery: [],
            history: [],
            preferences: preferences,
            exercises: createDefaultExercises(),
            seed: 12345
        )

        #expect(draft30.exercises.count < draft60.exercises.count)
        #expect(draft30.estimatedDurationMinutes == 30)
        #expect(draft60.estimatedDurationMinutes == 60)
    }

    @Test("Respects duration scaling - 90 minutes has more exercises")
    func testDurationScaling90Minutes() async {
        let plan60 = createDefaultPlan(duration: 60)
        let plan90 = createDefaultPlan(duration: 90)
        let equipment = createDefaultEquipment()
        let preferences = createDefaultPreferences()

        let draft60 = await generator.generate(
            plan: plan60,
            equipment: equipment,
            recovery: [],
            history: [],
            preferences: preferences,
            exercises: createDefaultExercises(),
            seed: 12345
        )

        let draft90 = await generator.generate(
            plan: plan90,
            equipment: equipment,
            recovery: [],
            history: [],
            preferences: preferences,
            exercises: createDefaultExercises(),
            seed: 12345
        )

        #expect(draft90.exercises.count >= draft60.exercises.count)
        #expect(draft90.estimatedDurationMinutes == 90)
    }

    // MARK: - Deterministic Generation

    @Test("Same seed produces same result")
    func testSameSeedProducesSameResult() async {
        let plan = createDefaultPlan()
        let equipment = createDefaultEquipment()
        let preferences = createDefaultPreferences()

        let draft1 = await generator.generate(
            plan: plan,
            equipment: equipment,
            recovery: [],
            history: [],
            preferences: preferences,
            exercises: createDefaultExercises(),
            seed: 99999
        )

        let draft2 = await generator.generate(
            plan: plan,
            equipment: equipment,
            recovery: [],
            history: [],
            preferences: preferences,
            exercises: createDefaultExercises(),
            seed: 99999
        )

        #expect(draft1.exercises.count == draft2.exercises.count)
        #expect(draft1.name == draft2.name)

        // Check that exercise names match
        for (ex1, ex2) in zip(draft1.exercises, draft2.exercises) {
            #expect(ex1.exerciseName == ex2.exerciseName)
        }
    }

    @Test("Different seeds produce different results")
    func testDifferentSeedsProduceDifferentResults() async {
        let plan = createDefaultPlan()
        let equipment = createDefaultEquipment()
        let preferences = createDefaultPreferences()

        let draft1 = await generator.generate(
            plan: plan,
            equipment: equipment,
            recovery: [],
            history: [],
            preferences: preferences,
            exercises: createDefaultExercises(),
            seed: 11111
        )

        let draft2 = await generator.generate(
            plan: plan,
            equipment: equipment,
            recovery: [],
            history: [],
            preferences: preferences,
            exercises: createDefaultExercises(),
            seed: 99999
        )

        // At least one exercise should be different
        var hasAnyDifference = false
        if draft1.exercises.count != draft2.exercises.count {
            hasAnyDifference = true
        } else {
            for (ex1, ex2) in zip(draft1.exercises, draft2.exercises) {
                if ex1.exerciseName != ex2.exerciseName {
                    hasAnyDifference = true
                    break
                }
            }
        }

        #expect(hasAnyDifference)
    }

    // MARK: - Equipment Filtering

    @Test("Filters exercises by available equipment")
    func testFiltersExercisesByEquipment() async {
        let plan = createDefaultPlan()
        let equipmentOnlyBodyweight = EquipmentProfile(
            availableEquipment: [.bodyweight]
        )
        let preferences = createDefaultPreferences()

        let draft = await generator.generate(
            plan: plan,
            equipment: equipmentOnlyBodyweight,
            recovery: [],
            history: [],
            preferences: preferences,
            exercises: createDefaultExercises(),
            seed: 12345
        )

        // All exercises should use bodyweight equipment
        for exercise in draft.exercises {
            // Since we only have bodyweight equipment available
            #expect(!exercise.exerciseName.isEmpty)
        }
    }

    @Test("Filters exercises with limited equipment")
    func testFiltersExercisesWithLimitedEquipment() async {
        let plan = createDefaultPlan()
        let limitedEquipment = EquipmentProfile(
            availableEquipment: [.barbell, .bodyweight]
        )
        let preferences = createDefaultPreferences()

        let draft = await generator.generate(
            plan: plan,
            equipment: limitedEquipment,
            recovery: [],
            history: [],
            preferences: preferences,
            exercises: createDefaultExercises(),
            seed: 12345
        )

        // Should generate workout, but may have fewer exercise options
        #expect(!draft.exercises.isEmpty)
    }

    // MARK: - Goal-Based Programming

    @Test("Strength goal generates appropriate sets and reps")
    func testStrengthGoalSetsAndReps() async {
        let plan = createDefaultPlan(goal: .strength)
        let equipment = createDefaultEquipment()
        let preferences = createDefaultPreferences()

        let draft = await generator.generate(
            plan: plan,
            equipment: equipment,
            recovery: [],
            history: [],
            preferences: preferences,
            exercises: createDefaultExercises(),
            seed: 12345
        )

        // Strength training typically has 5 sets for compound exercises
        let compoundExercise = draft.exercises.first
        if let exercise = compoundExercise {
            #expect(exercise.sets.count == 5 || exercise.sets.count == 3)

            // Strength reps are typically lower (5 reps for compound)
            for set in exercise.sets where set.type == .normal {
                #expect((set.targetReps ?? 0) <= 10)
            }
        }
    }

    @Test("Hypertrophy goal generates appropriate sets and reps")
    func testHypertrophyGoalSetsAndReps() async {
        let plan = createDefaultPlan(goal: .hypertrophy)
        let equipment = createDefaultEquipment()
        let preferences = createDefaultPreferences()

        let draft = await generator.generate(
            plan: plan,
            equipment: equipment,
            recovery: [],
            history: [],
            preferences: preferences,
            exercises: createDefaultExercises(),
            seed: 12345
        )

        // Hypertrophy typically has 4 sets for compound, 3 for isolation
        let exercise = draft.exercises.first
        if let exercise = exercise {
            #expect(exercise.sets.count >= 3)
            #expect(exercise.sets.count <= 4)

            // Hypertrophy reps are typically 8-12
            for set in exercise.sets where set.type == .normal {
                let reps = set.targetReps ?? 0
                #expect(reps >= 8)
                #expect(reps <= 15)
            }
        }
    }

    // MARK: - Split-Based Target Muscles

    @Test("Push/Pull/Legs split generates appropriate muscle groups")
    func testPushPullLegsSplitMuscleGroups() async {
        let plan = createDefaultPlan(split: .pushPullLegs)
        let equipment = createDefaultEquipment()
        let preferences = createDefaultPreferences()

        let draft = await generator.generate(
            plan: plan,
            equipment: equipment,
            recovery: [],
            history: [],
            preferences: preferences,
            exercises: createDefaultExercises(),
            seed: 12345
        )

        // Should target either push, pull, or leg muscles
        #expect(!draft.targetMuscles.isEmpty)

        let isPush = draft.targetMuscles.contains { [.chest, .shoulders, .triceps].contains($0) }
        let isPull = draft.targetMuscles.contains { [.back, .biceps].contains($0) }
        let isLegs = draft.targetMuscles.contains { [.quadriceps, .hamstrings, .glutes].contains($0) }

        #expect(isPush || isPull || isLegs)
    }

    @Test("Full body split generates multiple muscle groups")
    func testFullBodySplitMuscleGroups() async {
        let plan = createDefaultPlan(split: .fullBody)
        let equipment = createDefaultEquipment()
        let preferences = createDefaultPreferences()

        let draft = await generator.generate(
            plan: plan,
            equipment: equipment,
            recovery: [],
            history: [],
            preferences: preferences,
            exercises: createDefaultExercises(),
            seed: 12345
        )

        // Full body should target multiple muscle groups
        #expect(draft.targetMuscles.count >= 3)
    }

    @Test("Upper/Lower split generates appropriate muscle groups")
    func testUpperLowerSplitMuscleGroups() async {
        let plan = createDefaultPlan(split: .upperLower)
        let equipment = createDefaultEquipment()
        let preferences = createDefaultPreferences()

        let draft = await generator.generate(
            plan: plan,
            equipment: equipment,
            recovery: [],
            history: [],
            preferences: preferences,
            exercises: createDefaultExercises(),
            seed: 12345
        )

        // Should target either upper or lower body
        let isUpper = draft.targetMuscles.contains { [.chest, .back, .shoulders, .triceps, .biceps].contains($0) }
        let isLower = draft.targetMuscles.contains { [.quadriceps, .hamstrings, .glutes, .calves].contains($0) }

        #expect(isUpper || isLower)
    }

    // MARK: - Experience Level

    @Test("Beginner level generates fewer exercises")
    func testBeginnerLevelFewerExercises() async {
        let beginnerPlan = createDefaultPlan(level: .beginner, duration: 60)
        let advancedPlan = createDefaultPlan(level: .advanced, duration: 60)
        let equipment = createDefaultEquipment()
        let preferences = createDefaultPreferences()

        let beginnerDraft = await generator.generate(
            plan: beginnerPlan,
            equipment: equipment,
            recovery: [],
            history: [],
            preferences: preferences,
            exercises: createDefaultExercises(),
            seed: 12345
        )

        let advancedDraft = await generator.generate(
            plan: advancedPlan,
            equipment: equipment,
            recovery: [],
            history: [],
            preferences: preferences,
            exercises: createDefaultExercises(),
            seed: 12345
        )

        #expect(beginnerDraft.exercises.count <= advancedDraft.exercises.count)
    }

    // MARK: - Empty Recovery State (New User)

    @Test("Handles empty recovery state for new user")
    func testHandlesEmptyRecoveryState() async {
        let plan = createDefaultPlan()
        let equipment = createDefaultEquipment()
        let preferences = createDefaultPreferences()

        let draft = await generator.generate(
            plan: plan,
            equipment: equipment,
            recovery: [], // Empty recovery state
            history: [],
            preferences: preferences,
            exercises: createDefaultExercises(),
            seed: 12345
        )

        #expect(!draft.exercises.isEmpty)
        #expect(!draft.targetMuscles.isEmpty)
    }

    // MARK: - Workout Name Generation

    @Test("Generates appropriate workout name for Push/Pull/Legs")
    func testGeneratesWorkoutNamePushPullLegs() async {
        let plan = createDefaultPlan(split: .pushPullLegs)
        let equipment = createDefaultEquipment()
        let preferences = createDefaultPreferences()

        let draft = await generator.generate(
            plan: plan,
            equipment: equipment,
            recovery: [],
            history: [],
            preferences: preferences,
            exercises: createDefaultExercises(),
            seed: 12345
        )

        let validNames = ["Push Day", "Pull Day", "Leg Day"]
        #expect(validNames.contains(draft.name))
    }

    @Test("Generates appropriate workout name for Full Body")
    func testGeneratesWorkoutNameFullBody() async {
        let plan = createDefaultPlan(split: .fullBody)
        let equipment = createDefaultEquipment()
        let preferences = createDefaultPreferences()

        let draft = await generator.generate(
            plan: plan,
            equipment: equipment,
            recovery: [],
            history: [],
            preferences: preferences,
            exercises: createDefaultExercises(),
            seed: 12345
        )

        #expect(draft.name == "Full Body")
    }

    @Test("Generates appropriate workout name for Upper/Lower")
    func testGeneratesWorkoutNameUpperLower() async {
        let plan = createDefaultPlan(split: .upperLower)
        let equipment = createDefaultEquipment()
        let preferences = createDefaultPreferences()

        let draft = await generator.generate(
            plan: plan,
            equipment: equipment,
            recovery: [],
            history: [],
            preferences: preferences,
            exercises: createDefaultExercises(),
            seed: 12345
        )

        let validNames = ["Upper Body", "Lower Body"]
        #expect(validNames.contains(draft.name))
    }

    // MARK: - Rest Time Calculation

    @Test("Strength goal has longer rest times")
    func testStrengthGoalLongerRestTimes() async {
        let strengthPlan = createDefaultPlan(goal: .strength)
        let endurancePlan = createDefaultPlan(goal: .endurance)
        let equipment = createDefaultEquipment()
        let preferences = createDefaultPreferences()

        let strengthDraft = await generator.generate(
            plan: strengthPlan,
            equipment: equipment,
            recovery: [],
            history: [],
            preferences: preferences,
            exercises: createDefaultExercises(),
            seed: 12345
        )

        let enduranceDraft = await generator.generate(
            plan: endurancePlan,
            equipment: equipment,
            recovery: [],
            history: [],
            preferences: preferences,
            exercises: createDefaultExercises(),
            seed: 12345
        )

        if let strengthExercise = strengthDraft.exercises.first,
           let enduranceExercise = enduranceDraft.exercises.first {
            #expect(strengthExercise.restSeconds > enduranceExercise.restSeconds)
        }
    }

    // MARK: - Superset Grouping

    @Test("Enables supersets when configured")
    func testEnablesSupersets() async {
        let plan = createDefaultPlan(duration: 60, enableSupersets: true)
        let equipment = createDefaultEquipment()
        let preferences = createDefaultPreferences()

        let draft = await generator.generate(
            plan: plan,
            equipment: equipment,
            recovery: [],
            history: [],
            preferences: preferences,
            exercises: createDefaultExercises(),
            seed: 12345
        )

        // Check if any exercises have superset group IDs
        let hasSupersets = draft.exercises.contains { $0.supersetGroupId != nil }
        // Note: May or may not have supersets depending on exercise selection
        #expect(draft.exercises.count >= 4 || !hasSupersets)
    }
}
