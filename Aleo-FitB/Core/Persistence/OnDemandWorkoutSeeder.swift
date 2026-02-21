import Foundation
import SwiftData

struct OnDemandWorkoutSeeder {
    private static let seedVersionKey = "OnDemandWorkoutSeederVersion"
    private static let currentVersion = 3

    /// Seeds the database with curated on-demand workout templates, re-seeding when version changes
    static func seedIfNeeded(context: ModelContext) throws {
        let storedVersion = UserDefaults.standard.integer(forKey: seedVersionKey)

        // Recovery guard: if the version matches but the database is empty
        // (e.g. schema migration cleared data), force a re-seed
        if storedVersion >= currentVersion {
            let descriptor = FetchDescriptor<SavedWorkout>(
                predicate: #Predicate<SavedWorkout> { $0.isOnDemand == true }
            )
            let onDemandCount = (try? context.fetchCount(descriptor)) ?? 0
            if onDemandCount > 0 {
                return // Version matches and data exists — nothing to do
            }
            print("On-demand workout database is empty despite version match — forcing re-seed")
        }

        print("Seeding on-demand workout templates (v\(currentVersion))...")

        // Delete old on-demand templates
        let descriptor = FetchDescriptor<SavedWorkout>()
        let allWorkouts = try context.fetch(descriptor)
        for workout in allWorkouts where workout.isOnDemand {
            context.delete(workout)
        }

        // Seed all templates
        let templates = allTemplates()
        for template in templates {
            context.insert(template)
        }

        try context.save()
        UserDefaults.standard.set(currentVersion, forKey: seedVersionKey)
        print("Successfully seeded \(templates.count) on-demand workout templates")
    }

    // MARK: - All Templates

    static func allTemplates() -> [SavedWorkout] {
        var templates: [SavedWorkout] = []
        templates.append(contentsOf: abcSplitTemplates())
        templates.append(contentsOf: fullBodyTemplates())
        templates.append(contentsOf: pushPullLegsTemplates())
        templates.append(contentsOf: upperLowerTemplates())
        return templates
    }

    // MARK: - A/B/C Split (Hypertrophy — RP/WM Methodology)

    static func abcSplitTemplates() -> [SavedWorkout] {
        [abcWorkoutA(), abcWorkoutB(), abcWorkoutC()]
    }

    private static func abcWorkoutA() -> SavedWorkout {
        SavedWorkout(
            name: "Workout A: Back, Biceps, Calves",
            exercises: [
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Wide-Grip Lat Pulldown",
                    sets: 3, reps: 10, restSeconds: 20,
                    setType: .restPause,
                    notes: "Rest-Pause: perform to near failure, rest 15-20s, repeat for 3 mini-sets (15-30 total reps). Focus on pulling with your back.",
                    equipment: .cable
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "One-Arm Dumbbell Row",
                    sets: 2, reps: 15, restSeconds: 90,
                    notes: "Straight sets of 12-20 reps. Keep your back flat and pull the dumbbell toward your hip.",
                    equipment: .dumbbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Barbell Curl",
                    sets: 3, reps: 10, restSeconds: 20,
                    setType: .restPause,
                    notes: "Rest-Pause: perform to near failure, rest 15-20s, repeat for 3 mini-sets. Keep elbows tucked.",
                    equipment: .barbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Standing Calf Raise",
                    sets: 2, reps: 15, restSeconds: 90,
                    notes: "Straight sets of 12-20 reps. Pause briefly at the top for peak contraction.",
                    equipment: .machine
                ),
            ],
            targetMuscles: [.back, .biceps, .calves],
            estimatedDurationMinutes: 45,
            goal: .hypertrophy,
            isOnDemand: true,
            splitType: .abcSplit,
            rotationIndex: 0
        )
    }

    private static func abcWorkoutB() -> SavedWorkout {
        SavedWorkout(
            name: "Workout B: Chest, Shoulders, Triceps",
            exercises: [
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Dumbbell Bench Press",
                    sets: 3, reps: 10, restSeconds: 20,
                    setType: .restPause,
                    notes: "Rest-Pause: perform to near failure, rest 15-20s, repeat for 3 mini-sets. Keep shoulders retracted.",
                    equipment: .dumbbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Incline Dumbbell Press",
                    sets: 2, reps: 12, restSeconds: 90,
                    notes: "Straight sets of 12-15 reps. Balances volume and intensity with the rest-pause sets.",
                    equipment: .dumbbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Dumbbell Shoulder Press",
                    sets: 3, reps: 10, restSeconds: 20,
                    setType: .restPause,
                    notes: "Rest-Pause: perform to near failure, rest 15-20s, repeat for 3 mini-sets. Keep elbows slightly in front.",
                    equipment: .dumbbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Overhead Tricep Extension",
                    sets: 3, reps: 10, restSeconds: 20,
                    setType: .restPause,
                    notes: "Rest-Pause: perform to near failure, rest 15-20s, repeat for 3 mini-sets. Move only at the elbows.",
                    equipment: .dumbbell
                ),
            ],
            targetMuscles: [.chest, .shoulders, .triceps],
            estimatedDurationMinutes: 45,
            goal: .hypertrophy,
            isOnDemand: true,
            splitType: .abcSplit,
            rotationIndex: 1
        )
    }

    private static func abcWorkoutC() -> SavedWorkout {
        SavedWorkout(
            name: "Workout C: Legs & Glutes",
            exercises: [
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Barbell Squat",
                    sets: 2, reps: 15, restSeconds: 90,
                    notes: "Straight sets of 12-20 reps. Focus on depth and bracing your core.",
                    equipment: .barbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Leg Press",
                    sets: 1, reps: 20, restSeconds: 0,
                    setType: .widowmaker,
                    notes: "Widowmaker: 1 all-out set of 20 reps close to failure. Close stance for quads.",
                    equipment: .machine
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Romanian Deadlift",
                    sets: 2, reps: 15, restSeconds: 90,
                    notes: "Straight sets of 12-20 reps. Hinge at hips, feel the stretch in hamstrings.",
                    equipment: .barbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Lying Leg Curl",
                    sets: 1, reps: 20, restSeconds: 0,
                    setType: .widowmaker,
                    notes: "Widowmaker: 1 all-out set of 20 reps. Controlled tempo, avoid arching your back.",
                    equipment: .machine
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Barbell Hip Thrust",
                    sets: 2, reps: 15, restSeconds: 90,
                    notes: "Straight sets of 12-20 reps. Keep chin tucked, squeeze glutes at top.",
                    equipment: .barbell
                ),
            ],
            targetMuscles: [.quadriceps, .hamstrings, .glutes, .calves],
            estimatedDurationMinutes: 50,
            goal: .hypertrophy,
            isOnDemand: true,
            splitType: .abcSplit,
            rotationIndex: 2
        )
    }

    // MARK: - Full Body (3 workouts)

    static func fullBodyTemplates() -> [SavedWorkout] {
        [fullBodyA(), fullBodyB(), fullBodyC()]
    }

    private static func fullBodyA() -> SavedWorkout {
        SavedWorkout(
            name: "Full Body A: Squat Focus",
            exercises: [
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Barbell Squat",
                    sets: 3, reps: 8, restSeconds: 120,
                    notes: "Primary compound. Drive through your heels, keep chest up.",
                    equipment: .barbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Dumbbell Bench Press",
                    sets: 3, reps: 10, restSeconds: 90,
                    notes: "Upper push movement. Full range of motion, shoulders retracted.",
                    equipment: .dumbbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Barbell Row",
                    sets: 3, reps: 10, restSeconds: 90,
                    notes: "Upper pull movement. Slight torso lean, pull to lower chest.",
                    equipment: .barbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Dumbbell Shoulder Press",
                    sets: 2, reps: 12, restSeconds: 60,
                    notes: "Shoulder isolation. Keep elbows slightly in front of your body.",
                    equipment: .dumbbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Barbell Curl",
                    sets: 2, reps: 12, restSeconds: 60,
                    notes: "Bicep work. Avoid swinging, strict form.",
                    equipment: .barbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Tricep Pushdown",
                    sets: 2, reps: 12, restSeconds: 60,
                    notes: "Tricep isolation. Keep elbows pinned to your sides.",
                    equipment: .cable
                ),
            ],
            targetMuscles: [.quadriceps, .glutes, .chest, .back, .shoulders, .biceps, .triceps],
            estimatedDurationMinutes: 55,
            goal: .hypertrophy,
            isOnDemand: true,
            splitType: .fullBody,
            rotationIndex: 0
        )
    }

    private static func fullBodyB() -> SavedWorkout {
        SavedWorkout(
            name: "Full Body B: Hinge Focus",
            exercises: [
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Romanian Deadlift",
                    sets: 3, reps: 8, restSeconds: 120,
                    notes: "Primary hinge. Neutral spine, hinge at hips, feel hamstring stretch.",
                    equipment: .barbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Incline Dumbbell Press",
                    sets: 3, reps: 10, restSeconds: 90,
                    notes: "Upper chest emphasis. 30-45 degree incline.",
                    equipment: .dumbbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Lat Pulldown",
                    sets: 3, reps: 10, restSeconds: 90,
                    notes: "Vertical pull. Lean back slightly, pull to upper chest.",
                    equipment: .cable
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Lateral Raise",
                    sets: 2, reps: 15, restSeconds: 60,
                    notes: "Side delts. Light weight, controlled tempo, slight bend in elbows.",
                    equipment: .dumbbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Hammer Curl",
                    sets: 2, reps: 12, restSeconds: 60,
                    notes: "Brachialis and bicep. Neutral grip, strict movement.",
                    equipment: .dumbbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Overhead Tricep Extension",
                    sets: 2, reps: 12, restSeconds: 60,
                    notes: "Long head tricep emphasis. Keep upper arms close to head.",
                    equipment: .dumbbell
                ),
            ],
            targetMuscles: [.hamstrings, .glutes, .chest, .back, .shoulders, .biceps, .triceps],
            estimatedDurationMinutes: 55,
            goal: .hypertrophy,
            isOnDemand: true,
            splitType: .fullBody,
            rotationIndex: 1
        )
    }

    private static func fullBodyC() -> SavedWorkout {
        SavedWorkout(
            name: "Full Body C: Unilateral Focus",
            exercises: [
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Bulgarian Split Squat",
                    sets: 3, reps: 10, restSeconds: 90,
                    notes: "Unilateral leg work. Back foot elevated, front knee tracks over toes.",
                    equipment: .dumbbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Dumbbell Bench Press",
                    sets: 3, reps: 10, restSeconds: 90,
                    notes: "Horizontal push. Full range, controlled descent.",
                    equipment: .dumbbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Cable Row",
                    sets: 3, reps: 10, restSeconds: 90,
                    notes: "Horizontal pull. Squeeze shoulder blades together at peak contraction.",
                    equipment: .cable
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Lying Leg Curl",
                    sets: 2, reps: 12, restSeconds: 60,
                    notes: "Hamstring isolation. Controlled tempo throughout.",
                    equipment: .machine
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Face Pull",
                    sets: 2, reps: 15, restSeconds: 60,
                    notes: "Rear delts and upper back. Pull to forehead level, externally rotate.",
                    equipment: .cable
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Standing Calf Raise",
                    sets: 2, reps: 15, restSeconds: 60,
                    notes: "Full range of motion. Pause at the top.",
                    equipment: .machine
                ),
            ],
            targetMuscles: [.quadriceps, .glutes, .chest, .back, .hamstrings, .shoulders, .calves],
            estimatedDurationMinutes: 55,
            goal: .hypertrophy,
            isOnDemand: true,
            splitType: .fullBody,
            rotationIndex: 2
        )
    }

    // MARK: - Push/Pull/Legs (3 workouts)

    static func pushPullLegsTemplates() -> [SavedWorkout] {
        [pplPush(), pplPull(), pplLegs()]
    }

    private static func pplPush() -> SavedWorkout {
        SavedWorkout(
            name: "Push Day: Chest, Shoulders, Triceps",
            exercises: [
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Barbell Bench Press",
                    sets: 4, reps: 8, restSeconds: 120,
                    notes: "Primary pressing movement. Arch slightly, retract scapulae.",
                    equipment: .barbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Incline Dumbbell Press",
                    sets: 3, reps: 10, restSeconds: 90,
                    notes: "Upper chest emphasis. 30-45 degree angle.",
                    equipment: .dumbbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Dumbbell Shoulder Press",
                    sets: 3, reps: 10, restSeconds: 90,
                    notes: "Overhead press. Keep core tight, press evenly.",
                    equipment: .dumbbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Lateral Raise",
                    sets: 3, reps: 15, restSeconds: 60,
                    notes: "Side delts. Light weight, raise to shoulder height.",
                    equipment: .dumbbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Tricep Pushdown",
                    sets: 3, reps: 12, restSeconds: 60,
                    notes: "Keep elbows pinned. Full extension at bottom.",
                    equipment: .cable
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Overhead Tricep Extension",
                    sets: 2, reps: 12, restSeconds: 60,
                    notes: "Long head focus. Keep upper arms vertical.",
                    equipment: .dumbbell
                ),
            ],
            targetMuscles: [.chest, .shoulders, .triceps],
            estimatedDurationMinutes: 60,
            goal: .hypertrophy,
            isOnDemand: true,
            splitType: .pushPullLegs,
            rotationIndex: 0
        )
    }

    private static func pplPull() -> SavedWorkout {
        SavedWorkout(
            name: "Pull Day: Back, Biceps, Rear Delts",
            exercises: [
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Barbell Row",
                    sets: 4, reps: 8, restSeconds: 120,
                    notes: "Primary back builder. Slight torso lean, pull to lower chest.",
                    equipment: .barbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Lat Pulldown",
                    sets: 3, reps: 10, restSeconds: 90,
                    notes: "Back width. Wide grip, pull to upper chest.",
                    equipment: .cable
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Cable Row",
                    sets: 3, reps: 10, restSeconds: 90,
                    notes: "Back thickness. Squeeze at peak contraction.",
                    equipment: .cable
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Face Pull",
                    sets: 3, reps: 15, restSeconds: 60,
                    notes: "Rear delts and rotator cuff. Pull to forehead, externally rotate.",
                    equipment: .cable
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Barbell Curl",
                    sets: 3, reps: 10, restSeconds: 60,
                    notes: "Bicep mass builder. No swinging.",
                    equipment: .barbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Hammer Curl",
                    sets: 2, reps: 12, restSeconds: 60,
                    notes: "Brachialis and forearms. Neutral grip, strict form.",
                    equipment: .dumbbell
                ),
            ],
            targetMuscles: [.back, .biceps, .shoulders],
            estimatedDurationMinutes: 60,
            goal: .hypertrophy,
            isOnDemand: true,
            splitType: .pushPullLegs,
            rotationIndex: 1
        )
    }

    private static func pplLegs() -> SavedWorkout {
        SavedWorkout(
            name: "Leg Day: Quads, Hamstrings, Glutes",
            exercises: [
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Barbell Squat",
                    sets: 4, reps: 8, restSeconds: 150,
                    notes: "Primary leg builder. Full depth, drive through midfoot.",
                    equipment: .barbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Romanian Deadlift",
                    sets: 3, reps: 10, restSeconds: 90,
                    notes: "Hamstring and glute focus. Hip hinge, neutral spine.",
                    equipment: .barbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Leg Press",
                    sets: 3, reps: 12, restSeconds: 90,
                    notes: "Quad emphasis. Feet shoulder-width, don't lock knees.",
                    equipment: .machine
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Lying Leg Curl",
                    sets: 3, reps: 12, restSeconds: 60,
                    notes: "Hamstring isolation. Controlled eccentric.",
                    equipment: .machine
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Standing Calf Raise",
                    sets: 3, reps: 15, restSeconds: 60,
                    notes: "Full range of motion. Pause at top and bottom.",
                    equipment: .machine
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Barbell Hip Thrust",
                    sets: 3, reps: 12, restSeconds: 90,
                    notes: "Glute builder. Squeeze hard at lockout.",
                    equipment: .barbell
                ),
            ],
            targetMuscles: [.quadriceps, .hamstrings, .glutes, .calves],
            estimatedDurationMinutes: 65,
            goal: .hypertrophy,
            isOnDemand: true,
            splitType: .pushPullLegs,
            rotationIndex: 2
        )
    }

    // MARK: - Upper/Lower (4 workouts)

    static func upperLowerTemplates() -> [SavedWorkout] {
        [upperA(), lowerA(), upperB(), lowerB()]
    }

    private static func upperA() -> SavedWorkout {
        SavedWorkout(
            name: "Upper A: Horizontal Emphasis",
            exercises: [
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Barbell Bench Press",
                    sets: 4, reps: 8, restSeconds: 120,
                    notes: "Primary horizontal push. Arch slightly, retract shoulders.",
                    equipment: .barbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Barbell Row",
                    sets: 4, reps: 8, restSeconds: 120,
                    notes: "Primary horizontal pull. Pull to lower chest, squeeze.",
                    equipment: .barbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Dumbbell Shoulder Press",
                    sets: 3, reps: 10, restSeconds: 90,
                    notes: "Shoulder work. Control the weight through full ROM.",
                    equipment: .dumbbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Lat Pulldown",
                    sets: 3, reps: 10, restSeconds: 90,
                    notes: "Back width. Pull to upper chest with slight lean.",
                    equipment: .cable
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Tricep Pushdown",
                    sets: 2, reps: 12, restSeconds: 60,
                    notes: "Tricep finisher. Full lockout at bottom.",
                    equipment: .cable
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Barbell Curl",
                    sets: 2, reps: 12, restSeconds: 60,
                    notes: "Bicep finisher. Strict form, no momentum.",
                    equipment: .barbell
                ),
            ],
            targetMuscles: [.chest, .back, .shoulders, .triceps, .biceps],
            estimatedDurationMinutes: 55,
            goal: .hypertrophy,
            isOnDemand: true,
            splitType: .upperLower,
            rotationIndex: 0
        )
    }

    private static func lowerA() -> SavedWorkout {
        SavedWorkout(
            name: "Lower A: Quad Dominant",
            exercises: [
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Barbell Squat",
                    sets: 4, reps: 8, restSeconds: 150,
                    notes: "Primary quad builder. Full depth, chest up.",
                    equipment: .barbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Romanian Deadlift",
                    sets: 3, reps: 10, restSeconds: 90,
                    notes: "Hamstring stretch. Neutral spine, hip hinge.",
                    equipment: .barbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Leg Press",
                    sets: 3, reps: 12, restSeconds: 90,
                    notes: "Quad volume. Moderate foot placement.",
                    equipment: .machine
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Lying Leg Curl",
                    sets: 3, reps: 12, restSeconds: 60,
                    notes: "Hamstring isolation. Controlled tempo.",
                    equipment: .machine
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Standing Calf Raise",
                    sets: 3, reps: 15, restSeconds: 60,
                    notes: "Full ROM. Pause at top for contraction.",
                    equipment: .machine
                ),
            ],
            targetMuscles: [.quadriceps, .hamstrings, .glutes, .calves],
            estimatedDurationMinutes: 55,
            goal: .hypertrophy,
            isOnDemand: true,
            splitType: .upperLower,
            rotationIndex: 1
        )
    }

    private static func upperB() -> SavedWorkout {
        SavedWorkout(
            name: "Upper B: Vertical Emphasis",
            exercises: [
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Dumbbell Shoulder Press",
                    sets: 4, reps: 8, restSeconds: 120,
                    notes: "Primary vertical push. Core tight, press evenly.",
                    equipment: .dumbbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Lat Pulldown",
                    sets: 4, reps: 8, restSeconds: 120,
                    notes: "Primary vertical pull. Wide grip, lean back slightly.",
                    equipment: .cable
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Incline Dumbbell Press",
                    sets: 3, reps: 10, restSeconds: 90,
                    notes: "Upper chest work. 30-45 degree angle.",
                    equipment: .dumbbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Cable Row",
                    sets: 3, reps: 10, restSeconds: 90,
                    notes: "Mid-back work. Squeeze shoulder blades.",
                    equipment: .cable
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Lateral Raise",
                    sets: 3, reps: 15, restSeconds: 60,
                    notes: "Side delt isolation. Light and controlled.",
                    equipment: .dumbbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Hammer Curl",
                    sets: 2, reps: 12, restSeconds: 60,
                    notes: "Bicep and brachialis. Neutral grip.",
                    equipment: .dumbbell
                ),
            ],
            targetMuscles: [.shoulders, .back, .chest, .biceps],
            estimatedDurationMinutes: 55,
            goal: .hypertrophy,
            isOnDemand: true,
            splitType: .upperLower,
            rotationIndex: 2
        )
    }

    private static func lowerB() -> SavedWorkout {
        SavedWorkout(
            name: "Lower B: Hip Dominant",
            exercises: [
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Romanian Deadlift",
                    sets: 4, reps: 8, restSeconds: 150,
                    notes: "Primary hip hinge. Neutral spine throughout.",
                    equipment: .barbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Barbell Squat",
                    sets: 3, reps: 10, restSeconds: 120,
                    notes: "Secondary quad work. Moderate depth.",
                    equipment: .barbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Barbell Hip Thrust",
                    sets: 3, reps: 12, restSeconds: 90,
                    notes: "Glute builder. Full hip extension, squeeze at top.",
                    equipment: .barbell
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Leg Press",
                    sets: 3, reps: 12, restSeconds: 90,
                    notes: "Additional quad volume. High foot placement for glutes.",
                    equipment: .machine
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Lying Leg Curl",
                    sets: 3, reps: 12, restSeconds: 60,
                    notes: "Hamstring isolation. Slow eccentric.",
                    equipment: .machine
                ),
                SavedExercise(
                    exerciseId: UUID().uuidString,
                    exerciseName: "Standing Calf Raise",
                    sets: 3, reps: 15, restSeconds: 60,
                    notes: "Full ROM. Pause at bottom stretch.",
                    equipment: .machine
                ),
            ],
            targetMuscles: [.hamstrings, .glutes, .quadriceps, .calves],
            estimatedDurationMinutes: 60,
            goal: .hypertrophy,
            isOnDemand: true,
            splitType: .upperLower,
            rotationIndex: 3
        )
    }
}
