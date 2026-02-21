import Foundation
import SwiftData

// MARK: - Seeded Random Number Generator

struct SeededRandomNumberGenerator: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        // Xorshift64 produces only zeros if state is zero; guard against it.
        self.state = seed == 0 ? 1 : seed
    }

    mutating func next() -> UInt64 {
        // Xorshift64 algorithm
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        return state
    }
}

// MARK: - Workout Generator

struct WorkoutGenerator: WorkoutGenerating {

    nonisolated init() {}

    func generate(
        plan: TrainingPlan,
        equipment: EquipmentProfile,
        recovery: [RecoveryState],
        history: [WorkoutSession],
        preferences: UserPreferences,
        exercises: [Exercise],
        seed: UInt64? = nil
    ) async -> WorkoutDraft {
        var rng = SeededRandomNumberGenerator(seed: seed ?? UInt64.random(in: 0...UInt64.max))

        // 1. Determine target muscles based on split + day
        let targetMuscles = selectTargetMuscles(plan: plan, recovery: recovery, history: history, rng: &rng)

        // 2. Select exercises filtered by equipment + preferences
        let selectedExercises = selectExercises(
            targetMuscles: targetMuscles,
            equipment: equipment,
            preferences: preferences,
            history: history,
            plan: plan,
            allExercises: exercises,
            rng: &rng
        )

        // 3. Calculate sets/reps/weight based on goal + history
        let draftExercises = programExercises(
            exercises: selectedExercises,
            plan: plan,
            history: history,
            preferences: preferences,
            rng: &rng
        )

        // 4. Apply duration scaling
        let scaled = scaleToDuration(
            exercises: draftExercises,
            targetMinutes: plan.defaultDurationMinutes
        )

        // 5. Apply grouping (supersets/circuits) if enabled
        let grouped = applyGrouping(exercises: scaled, plan: plan, rng: &rng)

        let name = generateWorkoutName(targetMuscles: targetMuscles, plan: plan, history: history)

        return WorkoutDraft(
            name: name,
            exercises: grouped,
            targetMuscles: targetMuscles,
            estimatedDurationMinutes: plan.defaultDurationMinutes
        )
    }

    // MARK: - Target Muscle Selection

    private func selectTargetMuscles(
        plan: TrainingPlan,
        recovery: [RecoveryState],
        history: [WorkoutSession],
        rng: inout SeededRandomNumberGenerator
    ) -> [MuscleGroup] {
        let recoveryMap = Dictionary(
            recovery.map { ($0.muscleGroup, $0.calculatedFreshness()) },
            uniquingKeysWith: { first, _ in first }
        )

        switch plan.split {
        case .abcSplit:
            // Rotate through A/B/C: Back+Bi, Chest+Shoulders+Tri, Legs
            let dayIndex = getWorkoutNumber(history: history) % 3
            switch dayIndex {
            case 0: return [.back, .biceps, .calves]
            case 1: return [.chest, .shoulders, .triceps]
            default: return [.quadriceps, .hamstrings, .glutes, .calves]
            }

        case .fullBody:
            // Target all major muscle groups with fresh muscles prioritized
            var muscles: [MuscleGroup] = [.chest, .back, .quadriceps, .hamstrings, .shoulders]
            muscles.sort { getMuscleScore($0, recoveryMap: recoveryMap) > getMuscleScore($1, recoveryMap: recoveryMap) }
            return Array(muscles.prefix(5))

        case .upperLower:
            // Alternate between upper and lower
            let isUpperDay = getWorkoutNumber(history: history) % 2 == 0
            if isUpperDay {
                return [.chest, .back, .shoulders, .triceps, .biceps]
            } else {
                return [.quadriceps, .hamstrings, .glutes, .calves]
            }

        case .pushPullLegs:
            // Rotate through push/pull/legs
            let dayIndex = getWorkoutNumber(history: history) % 3
            switch dayIndex {
            case 0: // Push
                return [.chest, .shoulders, .triceps]
            case 1: // Pull
                return [.back, .biceps, .forearms]
            default: // Legs
                return [.quadriceps, .hamstrings, .glutes, .calves]
            }

        case .custom:
            // Use recovery-based selection
            var allMuscles = MuscleGroup.allCases
            allMuscles.sort { getMuscleScore($0, recoveryMap: recoveryMap) > getMuscleScore($1, recoveryMap: recoveryMap) }
            return Array(allMuscles.prefix(4))
        }
    }

    private func getMuscleScore(_ muscle: MuscleGroup, recoveryMap: [String: Double]) -> Double {
        recoveryMap[muscle.rawValue] ?? 100
    }

    private func getWorkoutNumber(history: [WorkoutSession]) -> Int {
        history.filter { $0.status == .completed }.count
    }

    // MARK: - Exercise Selection

    private func selectExercises(
        targetMuscles: [MuscleGroup],
        equipment: EquipmentProfile,
        preferences: UserPreferences,
        history: [WorkoutSession],
        plan: TrainingPlan,
        allExercises: [Exercise],
        rng: inout SeededRandomNumberGenerator
    ) -> [Exercise] {
        // Filter exercises by available equipment and user exclusions
        let exercisePool = allExercises.filter { exercise in
            equipment.availableEquipment.contains(exercise.equipment)
            && !preferences.excludedExerciseIds.contains(exercise.id)
        }

        var selected: [Exercise] = []
        var compoundExercises: [Exercise] = []
        var isolationExercises: [Exercise] = []

        // Separate by movement type
        for exercise in exercisePool {
            let matchesMuscles = exercise.primaryMuscles.contains(where: { targetMuscles.contains($0) })
            guard matchesMuscles else { continue }

            if exercise.movement == .compound {
                compoundExercises.append(exercise)
            } else {
                isolationExercises.append(exercise)
            }
        }

        // Shuffle with seeded RNG
        compoundExercises.shuffle(using: &rng)
        isolationExercises.shuffle(using: &rng)

        // Prioritize compound exercises first
        let compoundCount: Int
        let isolationCount: Int

        switch plan.experienceLevel {
        case .beginner:
            compoundCount = 3
            isolationCount = 2
        case .intermediate:
            compoundCount = 4
            isolationCount = 3
        case .advanced:
            compoundCount = 5
            isolationCount = 4
        }

        selected.append(contentsOf: compoundExercises.prefix(compoundCount))
        selected.append(contentsOf: isolationExercises.prefix(isolationCount))

        return selected
    }

    // MARK: - Exercise Programming

    private func programExercises(
        exercises: [Exercise],
        plan: TrainingPlan,
        history: [WorkoutSession],
        preferences: UserPreferences,
        rng: inout SeededRandomNumberGenerator
    ) -> [WorkoutDraft.DraftExercise] {
        exercises.enumerated().map { index, exercise in
            let sets = calculateSets(for: exercise, plan: plan)
            let restSeconds = calculateRestTime(for: exercise, plan: plan)

            let draftSets = (0..<sets).map { setIndex in
                createDraftSet(
                    exercise: exercise,
                    setIndex: setIndex,
                    totalSets: sets,
                    plan: plan,
                    history: history,
                    preferences: preferences
                )
            }

            return WorkoutDraft.DraftExercise(
                exerciseId: exercise.id,
                exerciseName: exercise.name,
                primaryMuscles: exercise.primaryMuscles,
                sets: draftSets,
                restSeconds: restSeconds,
                supersetGroupId: nil,
                notes: ""
            )
        }
    }

    private func calculateSets(for exercise: Exercise, plan: TrainingPlan) -> Int {
        switch plan.goal {
        case .strength:
            return exercise.movement == .compound ? 5 : 3
        case .hypertrophy:
            return exercise.movement == .compound ? 4 : 3
        case .endurance:
            return 3
        case .general:
            return exercise.movement == .compound ? 4 : 3
        }
    }

    private func calculateRestTime(for exercise: Exercise, plan: TrainingPlan) -> Int {
        switch plan.goal {
        case .strength:
            return exercise.movement == .compound ? 180 : 120
        case .hypertrophy:
            return exercise.movement == .compound ? 90 : 60
        case .endurance:
            return 45
        case .general:
            return 90
        }
    }

    private func createDraftSet(
        exercise: Exercise,
        setIndex: Int,
        totalSets: Int,
        plan: TrainingPlan,
        history: [WorkoutSession],
        preferences: UserPreferences
    ) -> WorkoutDraft.DraftSet {
        // First set is warmup for compound exercises
        let isWarmup = setIndex == 0 && exercise.movement == .compound && plan.includeWarmup
        let type: SetType = isWarmup ? .warmup : .normal

        let targetReps = calculateReps(for: exercise, plan: plan, isWarmup: isWarmup)
        let weight = calculateWeight(
            for: exercise,
            history: history,
            preferences: preferences,
            isWarmup: isWarmup
        )

        return WorkoutDraft.DraftSet(
            type: type,
            targetReps: targetReps,
            weight: weight,
            weightUnit: preferences.weightUnit.rawValue,
            durationSeconds: nil
        )
    }

    private func calculateReps(for exercise: Exercise, plan: TrainingPlan, isWarmup: Bool) -> Int {
        if isWarmup {
            return 8
        }

        switch plan.goal {
        case .strength:
            return exercise.movement == .compound ? 5 : 8
        case .hypertrophy:
            return exercise.movement == .compound ? 10 : 12
        case .endurance:
            return 15
        case .general:
            return 10
        }
    }

    private func calculateWeight(
        for exercise: Exercise,
        history: [WorkoutSession],
        preferences: UserPreferences,
        isWarmup: Bool
    ) -> Double? {
        if exercise.isBodyweight {
            return nil
        }

        // Find last time this exercise was performed
        let lastWeight = findLastWeight(exerciseId: exercise.id, history: history)

        let baseWeight: Double
        if let lastWeight = lastWeight {
            // Progressive overload: add 2.5-5% to last weight
            baseWeight = lastWeight * 1.025
        } else {
            // Starting weights based on equipment
            switch exercise.equipment {
            case .barbell:
                baseWeight = preferences.weightUnit == .lb ? 45 : 20
            case .dumbbell:
                baseWeight = preferences.weightUnit == .lb ? 25 : 10
            default:
                baseWeight = preferences.weightUnit == .lb ? 50 : 20
            }
        }

        return isWarmup ? baseWeight * 0.6 : baseWeight
    }

    private func findLastWeight(exerciseId: String, history: [WorkoutSession]) -> Double? {
        let recentSessions = history
            .filter { $0.status == .completed }
            .sorted { $0.completedAt ?? Date.distantPast > $1.completedAt ?? Date.distantPast }
            .prefix(10)

        for session in recentSessions {
            if let exerciseLog = session.exerciseLogs.first(where: { $0.exerciseId == exerciseId }) {
                let workingSets = exerciseLog.sets.filter { $0.type != .warmup && $0.weight != nil }
                if let maxWeight = workingSets.map({ $0.weight ?? 0 }).max(), maxWeight > 0 {
                    return maxWeight
                }
            }
        }

        return nil
    }

    // MARK: - Duration Scaling

    private func scaleToDuration(
        exercises: [WorkoutDraft.DraftExercise],
        targetMinutes: Int
    ) -> [WorkoutDraft.DraftExercise] {
        // Estimate time per exercise: ~5 min average (sets + rest)
        let estimatedMinutes = exercises.count * 5

        if estimatedMinutes <= targetMinutes {
            return exercises
        }

        // Trim exercises to fit duration
        let targetExerciseCount = max(3, targetMinutes / 5)
        return Array(exercises.prefix(targetExerciseCount))
    }

    // MARK: - Grouping (Supersets/Circuits)

    private func applyGrouping(
        exercises: [WorkoutDraft.DraftExercise],
        plan: TrainingPlan,
        rng: inout SeededRandomNumberGenerator
    ) -> [WorkoutDraft.DraftExercise] {
        guard plan.enableSupersets && exercises.count >= 4 else {
            return exercises
        }

        var grouped = exercises
        var supersetId = 0

        // Create supersets for isolation exercises targeting different muscles
        for i in stride(from: 0, to: grouped.count - 1, by: 2) {
            let first = grouped[i]
            let second = grouped[i + 1]

            // Only superset if muscles don't overlap significantly
            let musclesOverlap = Set(first.primaryMuscles).intersection(Set(second.primaryMuscles)).count > 0
            if !musclesOverlap {
                let groupId = "superset_\(supersetId)"
                grouped[i] = WorkoutDraft.DraftExercise(
                    exerciseId: first.exerciseId,
                    exerciseName: first.exerciseName,
                    primaryMuscles: first.primaryMuscles,
                    sets: first.sets,
                    restSeconds: first.restSeconds,
                    supersetGroupId: groupId,
                    notes: first.notes
                )
                grouped[i + 1] = WorkoutDraft.DraftExercise(
                    exerciseId: second.exerciseId,
                    exerciseName: second.exerciseName,
                    primaryMuscles: second.primaryMuscles,
                    sets: second.sets,
                    restSeconds: second.restSeconds,
                    supersetGroupId: groupId,
                    notes: second.notes
                )
                supersetId += 1
            }
        }

        return grouped
    }

    // MARK: - Name Generation

    private func generateWorkoutName(targetMuscles: [MuscleGroup], plan: TrainingPlan, history: [WorkoutSession]) -> String {
        switch plan.split {
        case .abcSplit:
            let dayIndex = getWorkoutNumber(history: history) % 3
            switch dayIndex {
            case 0: return "Workout A"
            case 1: return "Workout B"
            default: return "Workout C"
            }
        case .fullBody:
            return "Full Body"
        case .upperLower:
            let isUpper = targetMuscles.contains(where: { [.chest, .back, .shoulders].contains($0) })
            return isUpper ? "Upper Body" : "Lower Body"
        case .pushPullLegs:
            if targetMuscles.contains(where: { [.chest, .shoulders, .triceps].contains($0) }) {
                return "Push Day"
            } else if targetMuscles.contains(where: { [.back, .biceps].contains($0) }) {
                return "Pull Day"
            } else {
                return "Leg Day"
            }
        case .custom:
            if let primary = targetMuscles.first {
                return "\(primary.displayName) Focus"
            }
            return "Custom Workout"
        }
    }
}
