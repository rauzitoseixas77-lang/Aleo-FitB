import Foundation
import SwiftData
import Observation

@MainActor
@Observable
final class WorkoutHomeViewModel {
    private let planningService: WorkoutPlanningService

    // State
    var currentDraft: WorkoutDraft?
    var isLoading = false
    var errorMessage: String?
    var currentWorkoutName: String?
    var currentSplit: TrainingSplit = .abcSplit
    var workoutAnalysis: String?

    init(container: AppContainer) {
        let modelContext = ModelContext(container.modelContainer)
        let repository = WorkoutPlanningRepository(modelContext: modelContext)
        self.planningService = WorkoutPlanningService(repository: repository)
    }

    // MARK: - Load Next Workout (Split-Aware)

    func loadNextWorkout() async {
        isLoading = true
        errorMessage = nil

        do {
            let context = try planningService.loadContext()
            let plan = context.plan
            currentSplit = plan.split

            // Get templates for the user's selected split
            let templates = try planningService.fetchTemplates(for: plan.split)
            guard !templates.isEmpty else {
                errorMessage = "No workout templates found for \(plan.split.displayName). Please reinstall the app."
                isLoading = false
                return
            }

            // Determine next workout in rotation
            let nextIndex = planningService.determineNextRotationIndex(
                templates: templates,
                recentSessions: context.recentCompletedSessions
            )
            guard let template = templates.first(where: { $0.rotationIndex == nextIndex }) else {
                // Fallback to first template
                let template = templates[0]
                currentWorkoutName = template.name
                currentDraft = convertSavedToDraft(
                    workout: template,
                    plan: plan,
                    preferences: context.preferences,
                    equipment: context.equipment,
                    exerciseIndex: context.exerciseIndex,
                    mode: .regenerateSetsReps
                )
                workoutAnalysis = buildWorkoutAnalysis(plan: plan, equipment: context.equipment, draft: currentDraft)
                isLoading = false
                return
            }

            currentWorkoutName = template.name
            currentDraft = convertSavedToDraft(
                workout: template,
                plan: plan,
                preferences: context.preferences,
                equipment: context.equipment,
                exerciseIndex: context.exerciseIndex,
                mode: .regenerateSetsReps
            )
            workoutAnalysis = buildWorkoutAnalysis(plan: plan, equipment: context.equipment, draft: currentDraft)
            isLoading = false
        } catch {
            errorMessage = "Failed to load workout: \(error.localizedDescription)"
            isLoading = false
        }
    }

    func cycleToNextWorkout() async {
        isLoading = true
        errorMessage = nil

        do {
            let context = try planningService.loadContext()
            let plan = context.plan
            currentSplit = plan.split

            let templates = try planningService.fetchTemplates(for: plan.split)
            guard !templates.isEmpty else {
                isLoading = false
                return
            }

            // Find the current template and cycle to the next one
            let sorted = templates.sorted { $0.rotationIndex < $1.rotationIndex }
            let currentIndex = sorted.firstIndex(where: { $0.name == currentWorkoutName }) ?? -1
            let nextIndex = (currentIndex + 1) % sorted.count
            let template = sorted[nextIndex]

            currentWorkoutName = template.name
            currentDraft = convertSavedToDraft(
                workout: template,
                plan: plan,
                preferences: context.preferences,
                equipment: context.equipment,
                exerciseIndex: context.exerciseIndex,
                mode: .regenerateSetsReps
            )
            workoutAnalysis = buildWorkoutAnalysis(plan: plan, equipment: context.equipment, draft: currentDraft)
            isLoading = false
        } catch {
            errorMessage = "Failed to load workout: \(error.localizedDescription)"
            isLoading = false
        }
    }

    func loadSavedWorkout(_ workout: SavedWorkout, mode: SavedWorkoutLoadMode = .regenerateSetsReps) {
        do {
            let context = try planningService.loadContext()
            currentDraft = convertSavedToDraft(
                workout: workout,
                plan: context.plan,
                preferences: context.preferences,
                equipment: context.equipment,
                exerciseIndex: context.exerciseIndex,
                mode: mode,
                snapshotByExerciseId: context.snapshotByExerciseId
            )
            currentWorkoutName = workout.name
            workoutAnalysis = buildWorkoutAnalysis(plan: context.plan, equipment: context.equipment, draft: currentDraft)
        } catch {
            errorMessage = "Failed to load workout: \(error.localizedDescription)"
        }
    }

    func addExerciseFromLibrary(_ exercise: Exercise) {
        guard let draft = currentDraft else { return }
        do {
            let context = try planningService.loadContext()
            let plan = context.plan
            let snapshot = context.snapshotByExerciseId[exercise.id]

            let goalParams = GoalParameters.forGoal(plan.goal)
            let defaultSetType: SetType = goalParams.keepRestPause ? .restPause : .normal
            let setCount = max(2, goalParams.adjustSets(exercise.movement == .compound ? 3 : 2, setType: defaultSetType))
            let reps = goalParams.adjustReps(exercise.movement == .compound ? 8 : 12, setType: defaultSetType)
            let rest = goalParams.adjustRest(exercise.movement == .compound ? 90 : 60, setType: defaultSetType)
            let suggestedWeight = regenerateWeight(for: nil, snapshot: snapshot, goal: plan.goal, setType: defaultSetType)

            let sets = (0..<setCount).map { _ in
                    WorkoutDraft.DraftSet(
                        type: goalParams.adjustSetType(defaultSetType),
                        targetReps: reps,
                        weight: suggestedWeight,
                        weightUnit: snapshot?.weightUnit ?? context.preferences.weightUnit.rawValue,
                        durationSeconds: nil
                    )
                }

            let addedExercise = WorkoutDraft.DraftExercise(
                exerciseId: exercise.id,
                exerciseName: exercise.name,
                primaryMuscles: exercise.primaryMuscles,
                sets: sets,
                restSeconds: rest,
                supersetGroupId: nil,
                notes: exercise.instructions
            )

            let mergedMuscles = Array(Set(draft.targetMuscles + exercise.primaryMuscles))
            currentDraft = WorkoutDraft(
                name: draft.name,
                exercises: draft.exercises + [addedExercise],
                targetMuscles: mergedMuscles,
                estimatedDurationMinutes: draft.estimatedDurationMinutes + 8
            )

            workoutAnalysis = buildWorkoutAnalysis(plan: plan, equipment: context.equipment, draft: currentDraft)
        } catch {
            errorMessage = "Failed to add exercise: \(error.localizedDescription)"
        }
    }

    func removeExerciseFromDraft(at index: Int) {
        guard let draft = currentDraft,
              index >= 0, index < draft.exercises.count else { return }

        var exercises = draft.exercises
        exercises.remove(at: index)

        // Recalculate target muscles from remaining exercises
        let mergedMuscles = Array(Set(exercises.flatMap { $0.primaryMuscles }))
        let adjustedDuration = max(10, draft.estimatedDurationMinutes - 8)

        currentDraft = WorkoutDraft(
            name: draft.name,
            exercises: exercises,
            targetMuscles: mergedMuscles,
            estimatedDurationMinutes: adjustedDuration
        )

        do {
            let context = try planningService.loadContext()
            workoutAnalysis = buildWorkoutAnalysis(plan: context.plan, equipment: context.equipment, draft: currentDraft)
        } catch { }
    }

    func updateExerciseInDraft(at index: Int, updatedExercise: WorkoutDraft.DraftExercise) {
        guard let draft = currentDraft,
              index >= 0, index < draft.exercises.count else { return }

        var exercises = draft.exercises
        exercises[index] = updatedExercise

        let mergedMuscles = Array(Set(exercises.flatMap { $0.primaryMuscles }))

        currentDraft = WorkoutDraft(
            name: draft.name,
            exercises: exercises,
            targetMuscles: mergedMuscles,
            estimatedDurationMinutes: draft.estimatedDurationMinutes
        )
    }

    // MARK: - SavedWorkout → WorkoutDraft Conversion (Goal + Equipment Aware)

    func convertSavedToDraft(
        workout: SavedWorkout,
        plan: TrainingPlan,
        preferences: UserPreferences,
        equipment: EquipmentProfile,
        exerciseIndex: [String: Exercise],
        mode: SavedWorkoutLoadMode,
        snapshotByExerciseId: [String: ExerciseProgressSnapshot] = [:]
    ) -> WorkoutDraft {
        let goalParams = GoalParameters.forGoal(plan.goal)
        let availableEquipment = Set(equipment.availableEquipment)
        let exerciseIndexByName = Dictionary(exerciseIndex.values.map { ($0.name.lowercased(), $0) }, uniquingKeysWith: { first, _ in first })
        let applyGoalProgramming = (mode == .regenerateSetsReps)
        let regenerateWeightOnly = (mode == .regenerateWeightOnly)

        let draftExercises = workout.exercises.compactMap { saved -> WorkoutDraft.DraftExercise? in
            // Equipment filtering: substitute if needed
            guard let resolvedExercise = resolveExercise(
                name: saved.exerciseName,
                equipment: saved.equipment,
                availableEquipment: availableEquipment
            ) else {
                return nil
            }
            let exerciseName = resolvedExercise.name

            // Apply goal-based adjustments to sets/reps/rest
            let adjustedSets = applyGoalProgramming ? goalParams.adjustSets(saved.sets, setType: saved.setType) : saved.sets
            let adjustedReps = applyGoalProgramming ? goalParams.adjustReps(saved.reps, setType: saved.setType) : saved.reps
            let adjustedRest = applyGoalProgramming ? goalParams.adjustRest(saved.restSeconds, setType: saved.setType) : saved.restSeconds
            let adjustedSetType = applyGoalProgramming ? goalParams.adjustSetType(saved.setType) : saved.setType
            let snapshot = snapshotByExerciseId[saved.exerciseId]
            let weight = regenerateWeightOnly ? regenerateWeight(for: saved.weight, snapshot: snapshot, goal: plan.goal, setType: adjustedSetType) : saved.weight
            let matchedExercise = exerciseIndex[saved.exerciseId] ?? exerciseIndexByName[saved.exerciseName.lowercased()]
            let primaryMuscles = matchedExercise?.primaryMuscles ?? workout.targetMuscles

            let sets: [WorkoutDraft.DraftSet]
            switch adjustedSetType {
            case .restPause:
                sets = (0..<adjustedSets).map { _ in
                    WorkoutDraft.DraftSet(
                        type: .restPause,
                        targetReps: adjustedReps,
                        weight: weight,
                        weightUnit: saved.weightUnit.isEmpty ? preferences.weightUnit.rawValue : saved.weightUnit,
                        durationSeconds: nil
                    )
                }
            case .widowmaker:
                sets = [
                    WorkoutDraft.DraftSet(
                        type: .widowmaker,
                        targetReps: adjustedReps,
                        weight: weight,
                        weightUnit: saved.weightUnit.isEmpty ? preferences.weightUnit.rawValue : saved.weightUnit,
                        durationSeconds: nil
                    )
                ]
            default:
                sets = (0..<adjustedSets).map { _ in
                    WorkoutDraft.DraftSet(
                        type: .normal,
                        targetReps: adjustedReps,
                        weight: weight,
                        weightUnit: saved.weightUnit.isEmpty ? preferences.weightUnit.rawValue : saved.weightUnit,
                        durationSeconds: nil
                    )
                }
            }

            return WorkoutDraft.DraftExercise(
                exerciseId: saved.exerciseId,
                exerciseName: exerciseName,
                primaryMuscles: primaryMuscles,
                sets: sets,
                restSeconds: adjustedRest,
                supersetGroupId: nil,
                notes: saved.notes
            )
        }

        if draftExercises.isEmpty {
            let fallback = workout.exercises.map { saved in
                WorkoutDraft.DraftExercise(
                    exerciseId: saved.exerciseId,
                    exerciseName: saved.exerciseName,
                    primaryMuscles: workout.targetMuscles,
                    sets: [
                        WorkoutDraft.DraftSet(
                            type: .normal,
                            targetReps: saved.reps,
                            weight: saved.weight,
                            weightUnit: saved.weightUnit.isEmpty ? preferences.weightUnit.rawValue : saved.weightUnit,
                            durationSeconds: nil
                        )
                    ],
                    restSeconds: saved.restSeconds,
                    supersetGroupId: nil,
                    notes: saved.notes
                )
            }
            return WorkoutDraft(
                name: workout.name,
                exercises: fallback,
                targetMuscles: workout.targetMuscles,
                estimatedDurationMinutes: workout.estimatedDurationMinutes
            )
        }

        return WorkoutDraft(
            name: workout.name,
            exercises: draftExercises,
            targetMuscles: workout.targetMuscles,
            estimatedDurationMinutes: workout.estimatedDurationMinutes
        )
    }

    private func regenerateWeight(
        for savedWeight: Double?,
        snapshot: ExerciseProgressSnapshot?,
        goal: TrainingGoal,
        setType: SetType
    ) -> Double? {
        let historicalBase = max(savedWeight ?? 0, snapshot?.lastWeight ?? 0)
        guard historicalBase > 0 else { return savedWeight }

        // RIR-based progression: use actual performance feedback when available
        let rirMultiplier: Double
        if let averageRir = snapshot?.lastAverageRir {
            if averageRir >= 3 {
                // Easy sets — safe to increase weight (2.5-5% depending on goal)
                switch goal {
                case .strength: rirMultiplier = 1.05
                case .hypertrophy: rirMultiplier = 1.03
                case .endurance: rirMultiplier = 1.02
                case .general: rirMultiplier = 1.025
                }
            } else if averageRir >= 1 {
                // Challenging but manageable — maintain or micro-increase
                rirMultiplier = 1.0
            } else {
                // RIR 0 (failure) — reduce weight for safety
                rirMultiplier = 0.95
            }
        } else {
            // No RIR data — fall back to goal-based defaults
            switch goal {
            case .strength: rirMultiplier = 1.03
            case .hypertrophy: rirMultiplier = 1.02
            case .endurance: rirMultiplier = 0.97
            case .general: rirMultiplier = 1.0
            }
        }

        // Cap weekly increases at 5% for safety
        let cappedMultiplier = min(rirMultiplier, 1.05)

        let setTypeMultiplier: Double = (setType == .restPause || setType == .widowmaker) ? 0.95 : 1.0
        let raw = historicalBase * cappedMultiplier * setTypeMultiplier
        return (raw * 2).rounded() / 2
    }

    /// Returns a human-readable explanation of the weight suggestion source.
    func weightSuggestionReason(for exerciseId: String) -> String? {
        guard let context = try? planningService.loadContext(),
              let snapshot = context.snapshotByExerciseId[exerciseId] else {
            return nil
        }

        let weightStr = "\(Int(snapshot.lastWeight)) \(snapshot.weightUnit)"
        if let rir = snapshot.lastAverageRir {
            let rirStr = String(format: "%.1f", rir)
            if rir >= 3 {
                return "Based on last session: \(weightStr) @ RIR \(rirStr) — increasing weight"
            } else if rir >= 1 {
                return "Based on last session: \(weightStr) @ RIR \(rirStr) — maintaining weight"
            } else {
                return "Based on last session: \(weightStr) @ RIR \(rirStr) — reducing for safety"
            }
        } else if snapshot.lastWeight > 0 {
            return "Based on last session: \(weightStr)"
        }
        return nil
    }

    // MARK: - Equipment Substitution

    private func resolveExercise(
        name: String,
        equipment: ExerciseEquipment,
        availableEquipment: Set<ExerciseEquipment>
    ) -> (name: String, equipment: ExerciseEquipment)? {
        // If the required equipment is available, use the original exercise
        if availableEquipment.contains(equipment) {
            return (name, equipment)
        }

        // Try to find a substitution
        if let subs = Self.exerciseSubstitutions[name] {
            for sub in subs {
                if availableEquipment.contains(sub.equipment) {
                    return (sub.name, sub.equipment)
                }
            }
        }

        // No substitution found under current equipment constraints.
        return nil
    }

    private static let exerciseSubstitutions: [String: [(name: String, equipment: ExerciseEquipment)]] = [
        // Barbell → Dumbbell alternatives
        "Barbell Squat": [(name: "Goblet Squat", equipment: .dumbbell), (name: "Bodyweight Squat", equipment: .bodyweight)],
        "Barbell Bench Press": [(name: "Dumbbell Bench Press", equipment: .dumbbell), (name: "Push-Up", equipment: .bodyweight)],
        "Barbell Row": [(name: "Dumbbell Row", equipment: .dumbbell), (name: "Inverted Row", equipment: .bodyweight)],
        "Romanian Deadlift": [(name: "Dumbbell Romanian Deadlift", equipment: .dumbbell)],
        "Barbell Curl": [(name: "Dumbbell Curl", equipment: .dumbbell)],
        "Barbell Hip Thrust": [(name: "Dumbbell Hip Thrust", equipment: .dumbbell), (name: "Glute Bridge", equipment: .bodyweight)],
        // Cable → Dumbbell alternatives
        "Wide-Grip Lat Pulldown": [(name: "Dumbbell Pullover", equipment: .dumbbell), (name: "Resistance Band Lat Pulldown", equipment: .resistanceBand)],
        "Lat Pulldown": [(name: "Dumbbell Pullover", equipment: .dumbbell), (name: "Resistance Band Lat Pulldown", equipment: .resistanceBand)],
        "Cable Row": [(name: "One-Arm Dumbbell Row", equipment: .dumbbell), (name: "Resistance Band Row", equipment: .resistanceBand)],
        "Tricep Pushdown": [(name: "Overhead Tricep Extension", equipment: .dumbbell), (name: "Diamond Push-Up", equipment: .bodyweight)],
        "Face Pull": [(name: "Reverse Dumbbell Fly", equipment: .dumbbell), (name: "Band Pull-Apart", equipment: .resistanceBand)],
        // Machine → Free weight alternatives
        "Leg Press": [(name: "Goblet Squat", equipment: .dumbbell), (name: "Bulgarian Split Squat", equipment: .dumbbell)],
        "Lying Leg Curl": [(name: "Dumbbell Romanian Deadlift", equipment: .dumbbell), (name: "Nordic Curl", equipment: .bodyweight)],
        "Standing Calf Raise": [(name: "Dumbbell Calf Raise", equipment: .dumbbell), (name: "Bodyweight Calf Raise", equipment: .bodyweight)],
    ]

    private func buildWorkoutAnalysis(
        plan: TrainingPlan,
        equipment: EquipmentProfile,
        draft: WorkoutDraft?
    ) -> String {
        let goalLine: String
        switch plan.goal {
        case .strength:
            goalLine = "Goal is Strength, so programming prioritizes lower rep ranges, longer rest, and higher-intensity compounds."
        case .hypertrophy:
            goalLine = "Goal is Hypertrophy, so programming balances volume and intensity to maximize muscle growth."
        case .endurance:
            goalLine = "Goal is Endurance, so programming increases reps and shortens rest to improve work capacity."
        case .general:
            goalLine = "Goal is General Fitness, so programming uses balanced rep ranges and mixed movement patterns."
        }

        let splitLine = "Split is \(plan.split.displayName), with \(plan.workoutsPerWeek)x/week and a target duration of \(plan.defaultDurationMinutes) minutes."
        let equipmentLine = "Auto-planning is constrained by your available equipment (\(equipment.availableEquipment.count) selected types)."
        let draftLine = draft.map { "Current draft includes \($0.exercises.count) exercises targeting \($0.targetMuscles.count) muscle groups." } ?? "Draft is not loaded yet."
        return [goalLine, splitLine, equipmentLine, draftLine].joined(separator: " ")
    }
}

// MARK: - Goal-Based Programming Adjustments

struct GoalParameters {
    let repsMultiplier: Double
    let setsAdjustment: Int
    let restMultiplier: Double
    let minReps: Int
    let maxReps: Int
    let keepRestPause: Bool
    let keepWidowmaker: Bool

    static func forGoal(_ goal: TrainingGoal) -> GoalParameters {
        switch goal {
        case .strength:
            return GoalParameters(
                repsMultiplier: 0.5, setsAdjustment: 1, restMultiplier: 2.0,
                minReps: 3, maxReps: 6, keepRestPause: false, keepWidowmaker: false
            )
        case .hypertrophy:
            return GoalParameters(
                repsMultiplier: 1.0, setsAdjustment: 0, restMultiplier: 1.0,
                minReps: 6, maxReps: 15, keepRestPause: true, keepWidowmaker: true
            )
        case .endurance:
            return GoalParameters(
                repsMultiplier: 1.5, setsAdjustment: 0, restMultiplier: 0.5,
                minReps: 12, maxReps: 25, keepRestPause: false, keepWidowmaker: true
            )
        case .general:
            return GoalParameters(
                repsMultiplier: 1.0, setsAdjustment: 0, restMultiplier: 1.0,
                minReps: 8, maxReps: 15, keepRestPause: true, keepWidowmaker: true
            )
        }
    }

    func adjustSets(_ baseSets: Int, setType: SetType) -> Int {
        if setType == .widowmaker { return 1 }
        return max(1, baseSets + setsAdjustment)
    }

    func adjustReps(_ baseReps: Int, setType: SetType) -> Int {
        let adjusted = Int(Double(baseReps) * repsMultiplier)
        return min(max(adjusted, minReps), maxReps)
    }

    func adjustRest(_ baseRest: Int, setType: SetType) -> Int {
        if setType == .restPause && keepRestPause { return baseRest }
        let adjusted = Int(Double(baseRest) * restMultiplier)
        return min(max(adjusted, 20), 300)
    }

    func adjustSetType(_ setType: SetType) -> SetType {
        switch setType {
        case .restPause: return keepRestPause ? .restPause : .normal
        case .widowmaker: return keepWidowmaker ? .widowmaker : .normal
        default: return setType
        }
    }
}
