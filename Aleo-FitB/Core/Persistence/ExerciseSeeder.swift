import Foundation
import SwiftData

struct ExerciseSeeder {
    private static let seedVersionKey = "ExerciseSeederVersion"
    private static let currentVersion = 2

    /// Seeds the exercise database with default exercises if none exist or data was lost.
    static func seedIfNeeded(context: ModelContext) throws {
        let storedVersion = UserDefaults.standard.integer(forKey: seedVersionKey)
        let descriptor = FetchDescriptor<Exercise>()
        let count = try context.fetchCount(descriptor)

        // Recovery guard: even if version matches, re-seed if database is empty
        if storedVersion >= currentVersion && count > 0 {
            print("Exercise database already seeded with \(count) exercises")
            return
        }

        if storedVersion >= currentVersion && count == 0 {
            print("Exercise database is empty despite version match — forcing re-seed")
        }

        print("Seeding exercise database (v\(currentVersion))...")
        let exercises = defaultExercises()

        for exercise in exercises {
            context.insert(exercise)
        }

        try context.save()
        UserDefaults.standard.set(currentVersion, forKey: seedVersionKey)
        print("Successfully seeded \(exercises.count) exercises")
    }

    static func defaultExercises() -> [Exercise] {
        [
            // MARK: - Chest (Barbell)
            Exercise(name: "Barbell Bench Press", primaryMuscles: [.chest], secondaryMuscles: [.triceps, .shoulders], equipment: .barbell, movement: .compound, instructions: "Lie on flat bench, grip bar slightly wider than shoulder width, lower to chest, press up explosively."),
            Exercise(name: "Incline Barbell Bench Press", primaryMuscles: [.chest], secondaryMuscles: [.triceps, .shoulders], equipment: .barbell, movement: .compound, instructions: "Set bench to 30-45 degrees, perform bench press motion emphasizing upper chest."),
            Exercise(name: "Decline Barbell Bench Press", primaryMuscles: [.chest], secondaryMuscles: [.triceps, .shoulders], equipment: .barbell, movement: .compound, instructions: "Set bench to decline, lower bar to lower chest, press up emphasizing lower pecs."),

            // MARK: - Chest (Dumbbell)
            Exercise(name: "Dumbbell Bench Press", primaryMuscles: [.chest], secondaryMuscles: [.triceps, .shoulders], equipment: .dumbbell, movement: .compound, instructions: "Lie on bench with dumbbells at chest level, press up until arms extend, lower with control."),
            Exercise(name: "Flat Dumbbell Press", primaryMuscles: [.chest], secondaryMuscles: [.triceps, .shoulders], equipment: .dumbbell, movement: .compound, instructions: "Lie flat on bench, press dumbbells from chest to lockout, lower with control."),
            Exercise(name: "Incline Dumbbell Press", primaryMuscles: [.chest], secondaryMuscles: [.triceps, .shoulders], equipment: .dumbbell, movement: .compound, instructions: "On incline bench, press dumbbells from chest to lockout, focusing on upper pec contraction."),
            Exercise(name: "Decline Dumbbell Press", primaryMuscles: [.chest], secondaryMuscles: [.triceps, .shoulders], equipment: .dumbbell, movement: .compound, instructions: "On decline bench, press dumbbells from chest to lockout, emphasizing lower pecs."),
            Exercise(name: "Dumbbell Fly", primaryMuscles: [.chest], secondaryMuscles: [], equipment: .dumbbell, movement: .isolation, instructions: "Lie on bench, arms slightly bent, lower dumbbells in arc motion, squeeze chest at top."),
            Exercise(name: "Incline Dumbbell Fly", primaryMuscles: [.chest], secondaryMuscles: [], equipment: .dumbbell, movement: .isolation, instructions: "Lie on incline bench, lower dumbbells in wide arc, squeeze upper chest at top."),
            Exercise(name: "Dumbbell Pullover", primaryMuscles: [.chest], secondaryMuscles: [.back], equipment: .dumbbell, movement: .isolation, instructions: "Lie on bench, hold dumbbell overhead, lower behind head with slight elbow bend, pull back over chest."),

            // MARK: - Chest (Cable)
            Exercise(name: "Cable Fly", primaryMuscles: [.chest], secondaryMuscles: [], equipment: .cable, movement: .isolation, instructions: "Set cables high, grab handles, bring hands together in front of chest with slight bend in elbows."),
            Exercise(name: "Low Cable Fly", primaryMuscles: [.chest], secondaryMuscles: [.shoulders], equipment: .cable, movement: .isolation, instructions: "Set cables low, bring hands up and together in front of chest, targeting upper pecs."),
            Exercise(name: "Cable Crossover", primaryMuscles: [.chest], secondaryMuscles: [], equipment: .cable, movement: .isolation, instructions: "Set cables high, step forward, bring handles together in a downward arc squeezing chest."),

            // MARK: - Chest (Machine / Smith)
            Exercise(name: "Machine Chest Press", primaryMuscles: [.chest], secondaryMuscles: [.triceps], equipment: .machine, movement: .compound, instructions: "Adjust seat height, grip handles, press forward to full extension, control back."),
            Exercise(name: "Pec Deck", primaryMuscles: [.chest], secondaryMuscles: [], equipment: .machine, movement: .isolation, instructions: "Sit in machine, bring pads together in front of chest, squeeze pecs, control back."),
            Exercise(name: "Smith Machine Bench Press", primaryMuscles: [.chest], secondaryMuscles: [.triceps, .shoulders], equipment: .smithMachine, movement: .compound, instructions: "Lie on flat bench under Smith machine, unrack bar, lower to chest and press up."),
            Exercise(name: "Smith Machine Incline Press", primaryMuscles: [.chest], secondaryMuscles: [.triceps, .shoulders], equipment: .smithMachine, movement: .compound, instructions: "Set bench to incline under Smith machine, lower bar to upper chest and press up."),

            // MARK: - Chest (Bodyweight)
            Exercise(name: "Push-Up", primaryMuscles: [.chest], secondaryMuscles: [.triceps, .shoulders], equipment: .bodyweight, movement: .compound, instructions: "Hands shoulder-width apart, lower body until chest nearly touches floor, push back up.", isBodyweight: true),
            Exercise(name: "Chest Dips", primaryMuscles: [.chest], secondaryMuscles: [.triceps, .shoulders], equipment: .bodyweight, movement: .compound, instructions: "Lean forward on dip bars, lower body with elbows flared, press back up.", isBodyweight: true),
            Exercise(name: "Diamond Push-Up", primaryMuscles: [.chest], secondaryMuscles: [.triceps], equipment: .bodyweight, movement: .compound, instructions: "Place hands close together forming a diamond shape, lower chest to hands, press up.", isBodyweight: true),
            Exercise(name: "Wide Push-Up", primaryMuscles: [.chest], secondaryMuscles: [.shoulders], equipment: .bodyweight, movement: .compound, instructions: "Place hands wider than shoulder width, lower body to floor, press up engaging outer chest.", isBodyweight: true),

            // MARK: - Chest (Resistance Band)
            Exercise(name: "Resistance Band Chest Press", primaryMuscles: [.chest], secondaryMuscles: [.triceps, .shoulders], equipment: .resistanceBand, movement: .compound, instructions: "Anchor band behind you, press forward to full arm extension, control back."),

            // MARK: - Shoulders (Barbell)
            Exercise(name: "Overhead Press", primaryMuscles: [.shoulders], secondaryMuscles: [.triceps], equipment: .barbell, movement: .compound, instructions: "Press barbell from shoulder level to overhead lockout, keep core tight."),
            Exercise(name: "Push Press", primaryMuscles: [.shoulders], secondaryMuscles: [.triceps, .quadriceps], equipment: .barbell, movement: .compound, instructions: "Dip knees slightly, then explosively press barbell overhead using leg drive."),
            Exercise(name: "Barbell Upright Row", primaryMuscles: [.shoulders], secondaryMuscles: [.biceps], equipment: .barbell, movement: .compound, instructions: "Grip barbell narrow, pull up along body to chin level, leading with elbows."),
            Exercise(name: "Barbell Front Raise", primaryMuscles: [.shoulders], secondaryMuscles: [], equipment: .barbell, movement: .isolation, instructions: "Hold barbell at thighs, raise forward to shoulder height, lower with control."),
            Exercise(name: "Barbell Shrug", primaryMuscles: [.shoulders], secondaryMuscles: [], equipment: .barbell, movement: .isolation, instructions: "Hold barbell at thighs, shrug shoulders up toward ears, squeeze at top, lower slowly."),

            // MARK: - Shoulders (Dumbbell)
            Exercise(name: "Dumbbell Shoulder Press", primaryMuscles: [.shoulders], secondaryMuscles: [.triceps], equipment: .dumbbell, movement: .compound, instructions: "Start with dumbbells at shoulder height, press overhead to lockout, lower with control."),
            Exercise(name: "Lateral Raise", primaryMuscles: [.shoulders], secondaryMuscles: [], equipment: .dumbbell, movement: .isolation, instructions: "Hold dumbbells at sides, raise arms laterally to shoulder height, control down."),
            Exercise(name: "Front Raise", primaryMuscles: [.shoulders], secondaryMuscles: [], equipment: .dumbbell, movement: .isolation, instructions: "Hold dumbbells in front of thighs, raise forward to shoulder height, lower slowly."),
            Exercise(name: "Reverse Fly", primaryMuscles: [.shoulders], secondaryMuscles: [.back], equipment: .dumbbell, movement: .isolation, instructions: "Bend at hips, raise dumbbells laterally focusing on rear deltoids, squeeze at top."),
            Exercise(name: "Arnold Press", primaryMuscles: [.shoulders], secondaryMuscles: [.triceps], equipment: .dumbbell, movement: .compound, instructions: "Start palms facing body, press up while rotating to palms forward at top."),
            Exercise(name: "Dumbbell Shrug", primaryMuscles: [.shoulders], secondaryMuscles: [], equipment: .dumbbell, movement: .isolation, instructions: "Hold dumbbells at sides, shrug shoulders up toward ears, squeeze at top, lower slowly."),
            Exercise(name: "Dumbbell Upright Row", primaryMuscles: [.shoulders], secondaryMuscles: [.biceps], equipment: .dumbbell, movement: .compound, instructions: "Hold dumbbells in front of thighs, pull up along body to chin level, leading with elbows."),

            // MARK: - Shoulders (Cable)
            Exercise(name: "Cable Lateral Raise", primaryMuscles: [.shoulders], secondaryMuscles: [], equipment: .cable, movement: .isolation, instructions: "Stand sideways to cable, raise arm laterally across body to shoulder height.", isUnilateral: true),
            Exercise(name: "Face Pull", primaryMuscles: [.shoulders, .back], secondaryMuscles: [], equipment: .cable, movement: .isolation, instructions: "Set cable high, pull rope to face level, externally rotate shoulders, squeeze rear delts."),
            Exercise(name: "Cable Front Raise", primaryMuscles: [.shoulders], secondaryMuscles: [], equipment: .cable, movement: .isolation, instructions: "Stand facing away from low cable, raise handle forward to shoulder height."),
            Exercise(name: "Cable Reverse Fly", primaryMuscles: [.shoulders], secondaryMuscles: [.back], equipment: .cable, movement: .isolation, instructions: "Set cables at shoulder height, cross hands and pull outward, squeezing rear delts."),
            Exercise(name: "Cable Upright Row", primaryMuscles: [.shoulders], secondaryMuscles: [.biceps], equipment: .cable, movement: .compound, instructions: "Grip cable bar close, pull up along body to chin level, leading with elbows."),

            // MARK: - Shoulders (Machine / Smith)
            Exercise(name: "Smith Machine Overhead Press", primaryMuscles: [.shoulders], secondaryMuscles: [.triceps], equipment: .smithMachine, movement: .compound, instructions: "Seated or standing under Smith machine, press bar from shoulders to overhead lockout."),
            Exercise(name: "Machine Shoulder Press", primaryMuscles: [.shoulders], secondaryMuscles: [.triceps], equipment: .machine, movement: .compound, instructions: "Sit in machine, grip handles at shoulder height, press overhead to extension."),
            Exercise(name: "Machine Lateral Raise", primaryMuscles: [.shoulders], secondaryMuscles: [], equipment: .machine, movement: .isolation, instructions: "Sit in machine with arms against pads, raise laterally to shoulder height."),
            Exercise(name: "Reverse Pec Deck", primaryMuscles: [.shoulders], secondaryMuscles: [.back], equipment: .machine, movement: .isolation, instructions: "Sit facing the pec deck pad, grip handles and pull back squeezing rear delts."),

            // MARK: - Shoulders (Resistance Band)
            Exercise(name: "Band Pull-Apart", primaryMuscles: [.shoulders], secondaryMuscles: [.back], equipment: .resistanceBand, movement: .isolation, instructions: "Hold band at shoulder height, pull apart by squeezing shoulder blades, control back."),
            Exercise(name: "Resistance Band Shoulder Press", primaryMuscles: [.shoulders], secondaryMuscles: [.triceps], equipment: .resistanceBand, movement: .compound, instructions: "Stand on band, press handles overhead to full extension, lower with control."),
            Exercise(name: "Resistance Band Lateral Raise", primaryMuscles: [.shoulders], secondaryMuscles: [], equipment: .resistanceBand, movement: .isolation, instructions: "Stand on band, raise arms laterally to shoulder height, lower with control."),

            // MARK: - Triceps (Cable)
            Exercise(name: "Tricep Pushdown", primaryMuscles: [.triceps], secondaryMuscles: [], equipment: .cable, movement: .isolation, instructions: "Grip bar or rope at chest height, push down to full extension, control back up."),
            Exercise(name: "Overhead Cable Tricep Extension", primaryMuscles: [.triceps], secondaryMuscles: [], equipment: .cable, movement: .isolation, instructions: "Face away from low cable, hold rope overhead, extend arms forward, control back."),
            Exercise(name: "Tricep Rope Pushdown", primaryMuscles: [.triceps], secondaryMuscles: [], equipment: .cable, movement: .isolation, instructions: "Attach rope to high cable, push down splitting rope at bottom, squeeze triceps."),
            Exercise(name: "Single-Arm Cable Pushdown", primaryMuscles: [.triceps], secondaryMuscles: [], equipment: .cable, movement: .isolation, instructions: "Use single handle on high cable, push down to full extension with one arm.", isUnilateral: true),

            // MARK: - Triceps (Dumbbell)
            Exercise(name: "Overhead Tricep Extension", primaryMuscles: [.triceps], secondaryMuscles: [], equipment: .dumbbell, movement: .isolation, instructions: "Hold dumbbell overhead, lower behind head by bending elbows, extend back to start."),
            Exercise(name: "Dumbbell Kickback", primaryMuscles: [.triceps], secondaryMuscles: [], equipment: .dumbbell, movement: .isolation, instructions: "Bend over, upper arm parallel to floor, extend forearm back squeezing tricep.", isUnilateral: true),

            // MARK: - Triceps (Barbell / EZ Bar)
            Exercise(name: "Skull Crusher", primaryMuscles: [.triceps], secondaryMuscles: [], equipment: .ezBar, movement: .isolation, instructions: "Lie on bench, lower bar to forehead by bending elbows, extend arms back to lockout."),
            Exercise(name: "Close-Grip Bench Press", primaryMuscles: [.triceps], secondaryMuscles: [.chest], equipment: .barbell, movement: .compound, instructions: "Grip bar shoulder-width or narrower, lower to chest, press focusing on triceps."),
            Exercise(name: "EZ Bar Overhead Tricep Extension", primaryMuscles: [.triceps], secondaryMuscles: [], equipment: .ezBar, movement: .isolation, instructions: "Hold EZ bar overhead with narrow grip, lower behind head, extend back to lockout."),

            // MARK: - Triceps (Bodyweight)
            Exercise(name: "Tricep Dips", primaryMuscles: [.triceps], secondaryMuscles: [.chest, .shoulders], equipment: .bodyweight, movement: .compound, instructions: "Keep body upright on parallel bars, lower until upper arms parallel to ground, press up.", isBodyweight: true),
            Exercise(name: "Bench Dips", primaryMuscles: [.triceps], secondaryMuscles: [.chest, .shoulders], equipment: .bodyweight, movement: .compound, instructions: "Hands on bench behind you, lower body by bending elbows, press back up.", isBodyweight: true),

            // MARK: - Triceps (Machine)
            Exercise(name: "Machine Tricep Extension", primaryMuscles: [.triceps], secondaryMuscles: [], equipment: .machine, movement: .isolation, instructions: "Sit in machine, grip handles, extend arms downward squeezing triceps, control back."),

            // MARK: - Back (Barbell)
            Exercise(name: "Barbell Row", primaryMuscles: [.back], secondaryMuscles: [.biceps], equipment: .barbell, movement: .compound, instructions: "Bend at hips, grip bar, pull to lower chest/upper abdomen, squeeze shoulder blades."),
            Exercise(name: "Pendlay Row", primaryMuscles: [.back], secondaryMuscles: [.biceps], equipment: .barbell, movement: .compound, instructions: "Bend over with bar on floor, explosively row to lower chest, return to floor each rep."),
            Exercise(name: "T-Bar Row", primaryMuscles: [.back], secondaryMuscles: [.biceps], equipment: .barbell, movement: .compound, instructions: "Straddle bar, grip handles, pull to chest keeping back flat, squeeze at top."),

            // MARK: - Back (Dumbbell)
            Exercise(name: "Dumbbell Row", primaryMuscles: [.back], secondaryMuscles: [.biceps], equipment: .dumbbell, movement: .compound, instructions: "Support body with one hand on bench, row dumbbell to hip, focus on lat contraction.", isUnilateral: true),
            Exercise(name: "One-Arm Dumbbell Row", primaryMuscles: [.back], secondaryMuscles: [.biceps], equipment: .dumbbell, movement: .compound, instructions: "One hand and knee on bench, row dumbbell to hip with other arm, squeeze lat at top.", isUnilateral: true),
            Exercise(name: "Chest-Supported Dumbbell Row", primaryMuscles: [.back], secondaryMuscles: [.biceps], equipment: .dumbbell, movement: .compound, instructions: "Lie chest-down on incline bench, row dumbbells to hips, squeeze shoulder blades together."),
            Exercise(name: "Dumbbell Shrug", primaryMuscles: [.back], secondaryMuscles: [.shoulders], equipment: .dumbbell, movement: .isolation, instructions: "Hold dumbbells at sides, shrug shoulders toward ears, hold at top, lower slowly."),

            // MARK: - Back (Cable)
            Exercise(name: "Seated Cable Row", primaryMuscles: [.back], secondaryMuscles: [.biceps], equipment: .cable, movement: .compound, instructions: "Sit upright, pull handle to abdomen, squeeze shoulder blades together, control release."),
            Exercise(name: "Wide-Grip Lat Pulldown", primaryMuscles: [.back], secondaryMuscles: [.biceps], equipment: .cable, movement: .compound, instructions: "Grip bar wider than shoulder width, pull down to upper chest, squeeze lats, control up."),
            Exercise(name: "Straight-Arm Pulldown", primaryMuscles: [.back], secondaryMuscles: [], equipment: .cable, movement: .isolation, instructions: "Stand facing high cable, arms straight, pull bar down to thighs squeezing lats."),
            Exercise(name: "Single-Arm Cable Row", primaryMuscles: [.back], secondaryMuscles: [.biceps], equipment: .cable, movement: .compound, instructions: "Set cable at mid height, pull handle to hip with one arm, squeeze lat.", isUnilateral: true),
            Exercise(name: "Cable Pullover", primaryMuscles: [.back], secondaryMuscles: [.chest], equipment: .cable, movement: .isolation, instructions: "Stand facing high cable, pull bar down in arc from overhead to thighs with straight arms."),

            // MARK: - Back (Machine)
            Exercise(name: "Lat Pulldown", primaryMuscles: [.back], secondaryMuscles: [.biceps], equipment: .machine, movement: .compound, instructions: "Grip bar wide, pull down to upper chest, squeeze lats at bottom, control up."),
            Exercise(name: "Close-Grip Lat Pulldown", primaryMuscles: [.back], secondaryMuscles: [.biceps], equipment: .machine, movement: .compound, instructions: "Use V-bar or close grip handle, pull down to chest squeezing lats, control up."),
            Exercise(name: "Machine Row", primaryMuscles: [.back], secondaryMuscles: [.biceps], equipment: .machine, movement: .compound, instructions: "Adjust seat, grip handles, pull back squeezing shoulder blades, control forward."),
            Exercise(name: "Machine Pullover", primaryMuscles: [.back], secondaryMuscles: [.chest], equipment: .machine, movement: .isolation, instructions: "Sit in pullover machine, press arm pad down in arc squeezing lats."),

            // MARK: - Back (Bodyweight)
            Exercise(name: "Pull-Up", primaryMuscles: [.back], secondaryMuscles: [.biceps], equipment: .bodyweight, movement: .compound, instructions: "Hang from bar, pull body up until chin over bar, lower with control.", isBodyweight: true),
            Exercise(name: "Chin-Up", primaryMuscles: [.back, .biceps], secondaryMuscles: [], equipment: .bodyweight, movement: .compound, instructions: "Underhand grip on bar, pull up until chin clears bar, emphasizing bicep engagement.", isBodyweight: true),
            Exercise(name: "Neutral-Grip Pull-Up", primaryMuscles: [.back], secondaryMuscles: [.biceps], equipment: .bodyweight, movement: .compound, instructions: "Palms facing each other on parallel handles, pull up until chin clears handles.", isBodyweight: true),
            Exercise(name: "Muscle-Up", primaryMuscles: [.back], secondaryMuscles: [.chest, .triceps, .shoulders], equipment: .bodyweight, movement: .compound, instructions: "Pull up explosively and transition over the bar, pressing to full lockout on top.", isBodyweight: true),
            Exercise(name: "Inverted Row", primaryMuscles: [.back], secondaryMuscles: [.biceps], equipment: .bodyweight, movement: .compound, instructions: "Hang under a bar at waist height, pull chest to bar, lower with control.", isBodyweight: true),

            // MARK: - Back (Smith Machine / Trap Bar)
            Exercise(name: "Smith Machine Row", primaryMuscles: [.back], secondaryMuscles: [.biceps], equipment: .smithMachine, movement: .compound, instructions: "Bend at hips under Smith machine bar, row to abdomen, squeeze shoulder blades."),
            Exercise(name: "Trap Bar Row", primaryMuscles: [.back], secondaryMuscles: [.biceps], equipment: .trapBar, movement: .compound, instructions: "Bend at hips gripping trap bar handles, row to abdomen, squeeze shoulder blades."),

            // MARK: - Back (Resistance Band)
            Exercise(name: "Resistance Band Row", primaryMuscles: [.back], secondaryMuscles: [.biceps], equipment: .resistanceBand, movement: .compound, instructions: "Anchor band at mid height, pull handles to abdomen squeezing shoulder blades, control back."),
            Exercise(name: "Resistance Band Lat Pulldown", primaryMuscles: [.back], secondaryMuscles: [.biceps], equipment: .resistanceBand, movement: .compound, instructions: "Anchor band overhead, pull down to upper chest, squeeze lats, control up."),

            // MARK: - Biceps (Barbell)
            Exercise(name: "Barbell Curl", primaryMuscles: [.biceps], secondaryMuscles: [.forearms], equipment: .barbell, movement: .isolation, instructions: "Stand with barbell, curl to shoulders keeping elbows stationary, lower with control."),

            // MARK: - Biceps (EZ Bar)
            Exercise(name: "EZ Bar Curl", primaryMuscles: [.biceps], secondaryMuscles: [.forearms], equipment: .ezBar, movement: .isolation, instructions: "Stand with EZ bar, curl to shoulders using angled grip, lower with control."),
            Exercise(name: "Preacher Curl", primaryMuscles: [.biceps], secondaryMuscles: [], equipment: .ezBar, movement: .isolation, instructions: "Arms resting on preacher bench, curl bar up with full contraction, lower slowly."),
            Exercise(name: "EZ Bar Reverse Curl", primaryMuscles: [.biceps, .forearms], secondaryMuscles: [], equipment: .ezBar, movement: .isolation, instructions: "Grip EZ bar with palms down, curl up keeping elbows stationary, lower with control."),

            // MARK: - Biceps (Dumbbell)
            Exercise(name: "Dumbbell Curl", primaryMuscles: [.biceps], secondaryMuscles: [.forearms], equipment: .dumbbell, movement: .isolation, instructions: "Hold dumbbells at sides, curl up alternating or together, squeeze biceps at top."),
            Exercise(name: "Hammer Curl", primaryMuscles: [.biceps], secondaryMuscles: [.forearms], equipment: .dumbbell, movement: .isolation, instructions: "Neutral grip (palms facing), curl dumbbells keeping grip throughout movement."),
            Exercise(name: "Incline Dumbbell Curl", primaryMuscles: [.biceps], secondaryMuscles: [], equipment: .dumbbell, movement: .isolation, instructions: "Lie on incline bench, curl dumbbells with full range of motion, emphasize stretch."),
            Exercise(name: "Concentration Curl", primaryMuscles: [.biceps], secondaryMuscles: [], equipment: .dumbbell, movement: .isolation, instructions: "Sit, elbow braced on inner thigh, curl dumbbell to shoulder with full contraction.", isUnilateral: true),
            Exercise(name: "Zottman Curl", primaryMuscles: [.biceps], secondaryMuscles: [.forearms], equipment: .dumbbell, movement: .isolation, instructions: "Curl up with palms up, rotate to palms down at top, lower with pronated grip."),
            Exercise(name: "Cross-Body Hammer Curl", primaryMuscles: [.biceps], secondaryMuscles: [.forearms], equipment: .dumbbell, movement: .isolation, instructions: "Curl dumbbell across body toward opposite shoulder with neutral grip.", isUnilateral: true),

            // MARK: - Biceps (Cable)
            Exercise(name: "Cable Curl", primaryMuscles: [.biceps], secondaryMuscles: [], equipment: .cable, movement: .isolation, instructions: "Stand facing cable, curl handle to shoulders, maintain tension throughout."),
            Exercise(name: "Cable Hammer Curl", primaryMuscles: [.biceps], secondaryMuscles: [.forearms], equipment: .cable, movement: .isolation, instructions: "Use rope attachment on low cable, curl with neutral grip, squeeze at top."),

            // MARK: - Biceps (Machine)
            Exercise(name: "Machine Bicep Curl", primaryMuscles: [.biceps], secondaryMuscles: [], equipment: .machine, movement: .isolation, instructions: "Sit in curl machine, pad arms on rest, curl handles toward shoulders, lower with control."),

            // MARK: - Biceps (Resistance Band)
            Exercise(name: "Resistance Band Curl", primaryMuscles: [.biceps], secondaryMuscles: [.forearms], equipment: .resistanceBand, movement: .isolation, instructions: "Stand on band, curl handles to shoulders keeping elbows stationary, lower with control."),

            // MARK: - Quadriceps (Barbell)
            Exercise(name: "Barbell Squat", primaryMuscles: [.quadriceps], secondaryMuscles: [.glutes, .hamstrings], equipment: .barbell, movement: .compound, instructions: "Bar on upper back, descend until thighs parallel to ground, drive through heels to stand."),
            Exercise(name: "Front Squat", primaryMuscles: [.quadriceps], secondaryMuscles: [.glutes], equipment: .barbell, movement: .compound, instructions: "Bar rests on front shoulders, squat down keeping torso upright, press through heels."),
            Exercise(name: "Barbell Lunges", primaryMuscles: [.quadriceps], secondaryMuscles: [.glutes, .hamstrings], equipment: .barbell, movement: .compound, instructions: "Bar on upper back, step forward into lunge, drive through front heel to return.", isUnilateral: true),

            // MARK: - Quadriceps (Dumbbell)
            Exercise(name: "Goblet Squat", primaryMuscles: [.quadriceps], secondaryMuscles: [.glutes], equipment: .dumbbell, movement: .compound, instructions: "Hold dumbbell at chest, squat down keeping chest up, drive through heels."),
            Exercise(name: "Bulgarian Split Squat", primaryMuscles: [.quadriceps], secondaryMuscles: [.glutes], equipment: .dumbbell, movement: .compound, instructions: "Rear foot elevated on bench, lunge down with front leg, drive through heel to stand.", isUnilateral: true),
            Exercise(name: "Walking Lunges", primaryMuscles: [.quadriceps, .glutes], secondaryMuscles: [.hamstrings], equipment: .dumbbell, movement: .compound, instructions: "Step forward into lunge, alternate legs walking forward, keep torso upright.", isUnilateral: true),
            Exercise(name: "Dumbbell Step-Up", primaryMuscles: [.quadriceps], secondaryMuscles: [.glutes], equipment: .dumbbell, movement: .compound, instructions: "Hold dumbbells, step onto elevated platform driving through heel, step down with control.", isUnilateral: true),

            // MARK: - Quadriceps (Machine)
            Exercise(name: "Leg Press", primaryMuscles: [.quadriceps], secondaryMuscles: [.glutes], equipment: .machine, movement: .compound, instructions: "Feet shoulder-width on platform, lower weight to 90-degree knee bend, press through heels."),
            Exercise(name: "Leg Extension", primaryMuscles: [.quadriceps], secondaryMuscles: [], equipment: .machine, movement: .isolation, instructions: "Sit in machine, extend legs to straight position, squeeze quads, lower with control."),
            Exercise(name: "Hack Squat", primaryMuscles: [.quadriceps], secondaryMuscles: [.glutes], equipment: .machine, movement: .compound, instructions: "Back against machine pad, feet shoulder-width, squat down and press up through heels."),

            // MARK: - Quadriceps (Smith Machine)
            Exercise(name: "Smith Machine Squat", primaryMuscles: [.quadriceps], secondaryMuscles: [.glutes, .hamstrings], equipment: .smithMachine, movement: .compound, instructions: "Bar on upper back in Smith machine, squat down to parallel, press through heels to stand."),
            Exercise(name: "Smith Machine Lunges", primaryMuscles: [.quadriceps], secondaryMuscles: [.glutes], equipment: .smithMachine, movement: .compound, instructions: "Bar on upper back in Smith machine, step forward into lunge, drive through front heel.", isUnilateral: true),

            // MARK: - Quadriceps (Bodyweight)
            Exercise(name: "Bodyweight Squat", primaryMuscles: [.quadriceps], secondaryMuscles: [.glutes], equipment: .bodyweight, movement: .compound, instructions: "Feet shoulder-width apart, squat down keeping chest up, drive through heels to stand.", isBodyweight: true),
            Exercise(name: "Pistol Squat", primaryMuscles: [.quadriceps], secondaryMuscles: [.glutes], equipment: .bodyweight, movement: .compound, instructions: "Stand on one leg, squat down with other leg extended forward, press up to standing.", isBodyweight: true, isUnilateral: true),
            Exercise(name: "Jump Squat", primaryMuscles: [.quadriceps], secondaryMuscles: [.glutes, .calves], equipment: .bodyweight, movement: .compound, instructions: "Squat down, then explosively jump up, land softly and repeat.", isBodyweight: true),
            Exercise(name: "Box Jumps", primaryMuscles: [.quadriceps, .glutes], secondaryMuscles: [.calves], equipment: .bodyweight, movement: .compound, instructions: "Explosively jump onto box, step down, repeat. Focus on soft landing.", isBodyweight: true),

            // MARK: - Quadriceps (Kettlebell)
            Exercise(name: "Kettlebell Goblet Squat", primaryMuscles: [.quadriceps], secondaryMuscles: [.glutes], equipment: .kettlebell, movement: .compound, instructions: "Hold kettlebell at chest by horns, squat down keeping chest up, drive through heels."),

            // MARK: - Quadriceps (Resistance Band)
            Exercise(name: "Banded Squat", primaryMuscles: [.quadriceps], secondaryMuscles: [.glutes], equipment: .resistanceBand, movement: .compound, instructions: "Stand on band with feet shoulder-width, hold handles at shoulders, squat down and press up."),

            // MARK: - Hamstrings (Barbell)
            Exercise(name: "Romanian Deadlift", primaryMuscles: [.hamstrings], secondaryMuscles: [.glutes, .lowerBack], equipment: .barbell, movement: .compound, instructions: "Hinge at hips lowering bar along legs, feel hamstring stretch, return to standing."),
            Exercise(name: "Stiff-Leg Deadlift", primaryMuscles: [.hamstrings], secondaryMuscles: [.glutes, .lowerBack], equipment: .barbell, movement: .compound, instructions: "Keep legs nearly straight, hinge at hips lowering bar, feel deep hamstring stretch."),

            // MARK: - Hamstrings (Dumbbell)
            Exercise(name: "Dumbbell Romanian Deadlift", primaryMuscles: [.hamstrings], secondaryMuscles: [.glutes], equipment: .dumbbell, movement: .compound, instructions: "Hold dumbbells in front, hinge at hips lowering weights, feel hamstring stretch."),
            Exercise(name: "Single-Leg Dumbbell RDL", primaryMuscles: [.hamstrings], secondaryMuscles: [.glutes, .lowerBack], equipment: .dumbbell, movement: .compound, instructions: "Stand on one leg, hinge forward lowering dumbbell, extend free leg behind for balance.", isUnilateral: true),

            // MARK: - Hamstrings (Machine)
            Exercise(name: "Lying Leg Curl", primaryMuscles: [.hamstrings], secondaryMuscles: [], equipment: .machine, movement: .isolation, instructions: "Lie face down, curl legs toward glutes, squeeze hamstrings at top, lower slowly."),
            Exercise(name: "Seated Leg Curl", primaryMuscles: [.hamstrings], secondaryMuscles: [], equipment: .machine, movement: .isolation, instructions: "Sit in machine, curl legs down by flexing knees, squeeze at bottom, control up."),
            Exercise(name: "Leg Curl", primaryMuscles: [.hamstrings], secondaryMuscles: [], equipment: .machine, movement: .isolation, instructions: "Curl legs toward glutes against machine resistance, squeeze hamstrings, control back."),

            // MARK: - Hamstrings (Bodyweight)
            Exercise(name: "Nordic Hamstring Curl", primaryMuscles: [.hamstrings], secondaryMuscles: [], equipment: .bodyweight, movement: .isolation, instructions: "Kneel with ankles secured, lower body forward under control, push off floor to return.", isBodyweight: true),
            Exercise(name: "Glute-Ham Raise", primaryMuscles: [.hamstrings], secondaryMuscles: [.glutes], equipment: .bodyweight, movement: .compound, instructions: "Position in GHD, lower torso forward, curl back up using hamstrings.", isBodyweight: true),

            // MARK: - Hamstrings (Kettlebell)
            Exercise(name: "Kettlebell Romanian Deadlift", primaryMuscles: [.hamstrings], secondaryMuscles: [.glutes, .lowerBack], equipment: .kettlebell, movement: .compound, instructions: "Hold kettlebell in front, hinge at hips lowering weight, feel hamstring stretch."),

            // MARK: - Hamstrings (Resistance Band)
            Exercise(name: "Banded Leg Curl", primaryMuscles: [.hamstrings], secondaryMuscles: [], equipment: .resistanceBand, movement: .isolation, instructions: "Anchor band low, attach to ankle, curl heel toward glutes against resistance."),

            // MARK: - Glutes
            Exercise(name: "Barbell Hip Thrust", primaryMuscles: [.glutes], secondaryMuscles: [.hamstrings], equipment: .barbell, movement: .compound, instructions: "Upper back on bench, bar across hips, thrust hips up squeezing glutes at top."),
            Exercise(name: "Cable Kickback", primaryMuscles: [.glutes], secondaryMuscles: [], equipment: .cable, movement: .isolation, instructions: "Ankle strap attached, kick leg back squeezing glute, control forward.", isUnilateral: true),
            Exercise(name: "Cable Pull-Through", primaryMuscles: [.glutes], secondaryMuscles: [.hamstrings], equipment: .cable, movement: .compound, instructions: "Face away from low cable, hinge at hips, pull cable through legs by extending hips."),
            Exercise(name: "Smith Machine Hip Thrust", primaryMuscles: [.glutes], secondaryMuscles: [.hamstrings], equipment: .smithMachine, movement: .compound, instructions: "Upper back on bench, bar across hips in Smith machine, thrust hips up squeezing glutes."),
            Exercise(name: "Glute Bridge", primaryMuscles: [.glutes], secondaryMuscles: [.hamstrings], equipment: .bodyweight, movement: .compound, instructions: "Lie on back, feet flat, drive hips up squeezing glutes at top, lower with control.", isBodyweight: true),
            Exercise(name: "Dumbbell Hip Thrust", primaryMuscles: [.glutes], secondaryMuscles: [.hamstrings], equipment: .dumbbell, movement: .compound, instructions: "Upper back on bench, dumbbell on hips, thrust hips up squeezing glutes at top."),
            Exercise(name: "Banded Hip Thrust", primaryMuscles: [.glutes], secondaryMuscles: [.hamstrings], equipment: .resistanceBand, movement: .compound, instructions: "Loop band across hips and anchor below, thrust hips up squeezing glutes against resistance."),

            // MARK: - Calves
            Exercise(name: "Standing Calf Raise", primaryMuscles: [.calves], secondaryMuscles: [], equipment: .machine, movement: .isolation, instructions: "Stand on platform with heels hanging off, raise up on toes, lower below platform level."),
            Exercise(name: "Seated Calf Raise", primaryMuscles: [.calves], secondaryMuscles: [], equipment: .machine, movement: .isolation, instructions: "Sit with pads on knees, raise heels as high as possible, lower with control."),
            Exercise(name: "Smith Machine Calf Raise", primaryMuscles: [.calves], secondaryMuscles: [], equipment: .smithMachine, movement: .isolation, instructions: "Bar on back in Smith machine, stand on elevated surface, raise up on toes and lower."),
            Exercise(name: "Dumbbell Calf Raise", primaryMuscles: [.calves], secondaryMuscles: [], equipment: .dumbbell, movement: .isolation, instructions: "Hold dumbbells at sides, stand on edge of step, raise up on toes, lower with control."),
            Exercise(name: "Bodyweight Calf Raise", primaryMuscles: [.calves], secondaryMuscles: [], equipment: .bodyweight, movement: .isolation, instructions: "Stand on edge of step, raise up on toes as high as possible, lower below step level.", isBodyweight: true),

            // MARK: - Core (Abdominals)
            Exercise(name: "Plank", primaryMuscles: [.abdominals], secondaryMuscles: [.obliques], equipment: .bodyweight, movement: .isolation, instructions: "Hold forearm plank position, body straight from head to heels, engage core.", isBodyweight: true),
            Exercise(name: "Cable Crunch", primaryMuscles: [.abdominals], secondaryMuscles: [], equipment: .cable, movement: .isolation, instructions: "Kneel facing cable, hold rope behind head, crunch down engaging abs."),
            Exercise(name: "Hanging Leg Raise", primaryMuscles: [.abdominals], secondaryMuscles: [.obliques], equipment: .bodyweight, movement: .compound, instructions: "Hang from bar, raise legs to parallel or higher, lower with control.", isBodyweight: true),
            Exercise(name: "Hanging Knee Raise", primaryMuscles: [.abdominals], secondaryMuscles: [], equipment: .bodyweight, movement: .isolation, instructions: "Hang from bar, raise knees toward chest, lower with control.", isBodyweight: true),
            Exercise(name: "Ab Wheel Rollout", primaryMuscles: [.abdominals], secondaryMuscles: [.lowerBack], equipment: .bodyweight, movement: .compound, instructions: "From knees or feet, roll wheel forward extending body, pull back engaging core.", isBodyweight: true),
            Exercise(name: "Bicycle Crunches", primaryMuscles: [.abdominals, .obliques], secondaryMuscles: [], equipment: .bodyweight, movement: .isolation, instructions: "Lie on back, alternate bringing elbow to opposite knee in cycling motion.", isBodyweight: true),
            Exercise(name: "Crunch", primaryMuscles: [.abdominals], secondaryMuscles: [], equipment: .bodyweight, movement: .isolation, instructions: "Lie on back, curl upper body toward knees, squeeze abs at top, lower with control.", isBodyweight: true),
            Exercise(name: "Decline Sit-Up", primaryMuscles: [.abdominals], secondaryMuscles: [.obliques], equipment: .bodyweight, movement: .isolation, instructions: "Lie on decline bench, perform sit-up curling torso up, lower with control.", isBodyweight: true),
            Exercise(name: "V-Up", primaryMuscles: [.abdominals], secondaryMuscles: [], equipment: .bodyweight, movement: .isolation, instructions: "Lie flat, simultaneously raise legs and torso forming V shape, lower with control.", isBodyweight: true),
            Exercise(name: "Mountain Climbers", primaryMuscles: [.abdominals], secondaryMuscles: [.quadriceps, .shoulders], equipment: .bodyweight, movement: .compound, instructions: "In push-up position, rapidly alternate driving knees toward chest.", isBodyweight: true),
            Exercise(name: "Dead Bug", primaryMuscles: [.abdominals], secondaryMuscles: [], equipment: .bodyweight, movement: .isolation, instructions: "Lie on back, extend opposite arm and leg while pressing lower back into floor.", isBodyweight: true),
            Exercise(name: "Toes to Bar", primaryMuscles: [.abdominals], secondaryMuscles: [.obliques], equipment: .bodyweight, movement: .compound, instructions: "Hang from bar, raise feet to touch bar, lower with control.", isBodyweight: true),

            // MARK: - Core (Obliques)
            Exercise(name: "Russian Twist", primaryMuscles: [.obliques], secondaryMuscles: [.abdominals], equipment: .bodyweight, movement: .isolation, instructions: "Sit with feet elevated, rotate torso side to side, can hold weight for resistance.", isBodyweight: true),
            Exercise(name: "Side Plank", primaryMuscles: [.obliques], secondaryMuscles: [.abdominals], equipment: .bodyweight, movement: .isolation, instructions: "Support body on one forearm and side of foot, keep body straight, hold.", isBodyweight: true, isUnilateral: true),
            Exercise(name: "Cable Woodchop", primaryMuscles: [.obliques], secondaryMuscles: [.abdominals], equipment: .cable, movement: .compound, instructions: "Set cable high, rotate torso diagonally downward pulling handle across body."),
            Exercise(name: "Cable Pallof Press", primaryMuscles: [.obliques], secondaryMuscles: [.abdominals], equipment: .cable, movement: .isolation, instructions: "Stand sideways to cable, press handle straight out from chest resisting rotation, hold."),

            // MARK: - Lower Back
            Exercise(name: "Back Extension", primaryMuscles: [.lowerBack], secondaryMuscles: [.glutes, .hamstrings], equipment: .bodyweight, movement: .isolation, instructions: "Position in hyperextension bench, lower torso down, raise back up squeezing lower back.", isBodyweight: true),
            Exercise(name: "Good Morning", primaryMuscles: [.lowerBack], secondaryMuscles: [.hamstrings, .glutes], equipment: .barbell, movement: .compound, instructions: "Bar on upper back, hinge at hips pushing hips back, return to standing."),
            Exercise(name: "Reverse Hyperextension", primaryMuscles: [.lowerBack], secondaryMuscles: [.glutes, .hamstrings], equipment: .machine, movement: .isolation, instructions: "Lie face down on machine, raise legs behind you squeezing lower back and glutes."),
            Exercise(name: "Superman", primaryMuscles: [.lowerBack], secondaryMuscles: [.glutes], equipment: .bodyweight, movement: .isolation, instructions: "Lie face down, simultaneously raise arms and legs off floor, hold briefly, lower.", isBodyweight: true),
            Exercise(name: "Dumbbell Good Morning", primaryMuscles: [.lowerBack], secondaryMuscles: [.hamstrings, .glutes], equipment: .dumbbell, movement: .compound, instructions: "Hold dumbbells at shoulders, hinge at hips pushing hips back, return to standing."),

            // MARK: - Forearms
            Exercise(name: "Wrist Curl", primaryMuscles: [.forearms], secondaryMuscles: [], equipment: .barbell, movement: .isolation, instructions: "Sit with forearms on thighs palms up, curl barbell up using wrists, lower slowly."),
            Exercise(name: "Reverse Wrist Curl", primaryMuscles: [.forearms], secondaryMuscles: [], equipment: .barbell, movement: .isolation, instructions: "Sit with forearms on thighs palms down, extend wrists upward, lower slowly."),
            Exercise(name: "Dumbbell Wrist Curl", primaryMuscles: [.forearms], secondaryMuscles: [], equipment: .dumbbell, movement: .isolation, instructions: "Sit with forearm on thigh palm up, curl dumbbell up using wrist, lower slowly."),
            Exercise(name: "Reverse Dumbbell Wrist Curl", primaryMuscles: [.forearms], secondaryMuscles: [], equipment: .dumbbell, movement: .isolation, instructions: "Sit with forearm on thigh palm down, extend wrist upward, lower slowly."),
            Exercise(name: "Farmer's Walk", primaryMuscles: [.forearms], secondaryMuscles: [.shoulders, .back], equipment: .dumbbell, movement: .compound, instructions: "Hold heavy dumbbells at sides, walk forward with upright posture for distance or time."),
            Exercise(name: "Plate Pinch Hold", primaryMuscles: [.forearms], secondaryMuscles: [], equipment: .bodyweight, movement: .isolation, instructions: "Pinch two weight plates together smooth sides out, hold for time.", isBodyweight: true),
            Exercise(name: "Kettlebell Farmer's Walk", primaryMuscles: [.forearms], secondaryMuscles: [.shoulders, .back], equipment: .kettlebell, movement: .compound, instructions: "Hold heavy kettlebells at sides, walk forward with upright posture for distance or time."),

            // MARK: - Compound / Full Body (Barbell)
            Exercise(name: "Deadlift", primaryMuscles: [.back, .hamstrings], secondaryMuscles: [.glutes, .forearms, .lowerBack], equipment: .barbell, movement: .compound, instructions: "Feet hip-width, grip bar outside knees, lift by extending hips and knees, keep back straight."),
            Exercise(name: "Sumo Deadlift", primaryMuscles: [.back, .quadriceps], secondaryMuscles: [.glutes, .hamstrings, .forearms], equipment: .barbell, movement: .compound, instructions: "Wide stance with toes pointed out, grip bar between knees, lift by extending hips and knees."),
            Exercise(name: "Power Clean", primaryMuscles: [.back, .shoulders], secondaryMuscles: [.quadriceps, .hamstrings, .glutes], equipment: .barbell, movement: .compound, instructions: "Pull bar explosively from floor, catch in front rack position at shoulders."),
            Exercise(name: "Barbell Thruster", primaryMuscles: [.quadriceps, .shoulders], secondaryMuscles: [.glutes, .triceps], equipment: .barbell, movement: .compound, instructions: "Front squat then press overhead in one fluid motion, lower and repeat."),

            // MARK: - Compound / Full Body (Trap Bar)
            Exercise(name: "Trap Bar Deadlift", primaryMuscles: [.back, .quadriceps], secondaryMuscles: [.glutes, .hamstrings], equipment: .trapBar, movement: .compound, instructions: "Stand inside trap bar, grip handles, lift by extending hips and knees simultaneously."),
            Exercise(name: "Trap Bar Shrug", primaryMuscles: [.shoulders], secondaryMuscles: [.forearms], equipment: .trapBar, movement: .isolation, instructions: "Stand holding trap bar, shrug shoulders toward ears, squeeze at top, lower slowly."),
            Exercise(name: "Trap Bar Farmer's Walk", primaryMuscles: [.forearms], secondaryMuscles: [.shoulders, .back], equipment: .trapBar, movement: .compound, instructions: "Hold loaded trap bar at sides, walk forward with upright posture for distance or time."),

            // MARK: - Compound / Full Body (Kettlebell)
            Exercise(name: "Kettlebell Swings", primaryMuscles: [.glutes, .hamstrings], secondaryMuscles: [.back, .shoulders], equipment: .kettlebell, movement: .compound, instructions: "Hip hinge to swing kettlebell between legs, explosively extend hips to swing to chest height."),
            Exercise(name: "Kettlebell Clean and Press", primaryMuscles: [.shoulders], secondaryMuscles: [.back, .glutes, .triceps], equipment: .kettlebell, movement: .compound, instructions: "Clean kettlebell to rack position, then press overhead, lower and repeat.", isUnilateral: true),
            Exercise(name: "Kettlebell Snatch", primaryMuscles: [.shoulders], secondaryMuscles: [.back, .glutes, .hamstrings], equipment: .kettlebell, movement: .compound, instructions: "Swing kettlebell between legs and pull overhead in one explosive motion.", isUnilateral: true),
            Exercise(name: "Turkish Get-Up", primaryMuscles: [.shoulders], secondaryMuscles: [.abdominals, .glutes, .quadriceps], equipment: .kettlebell, movement: .compound, instructions: "Lie on back holding kettlebell overhead, stand up through a series of movements while keeping arm locked out.", isUnilateral: true),
            Exercise(name: "Kettlebell Windmill", primaryMuscles: [.obliques], secondaryMuscles: [.shoulders, .hamstrings], equipment: .kettlebell, movement: .compound, instructions: "Hold kettlebell overhead, hinge sideways at hips reaching free hand to floor.", isUnilateral: true),
            Exercise(name: "Kettlebell Thruster", primaryMuscles: [.quadriceps, .shoulders], secondaryMuscles: [.glutes, .triceps], equipment: .kettlebell, movement: .compound, instructions: "Hold kettlebells in rack position, squat down then press overhead in one fluid motion."),
            Exercise(name: "Kettlebell Row", primaryMuscles: [.back], secondaryMuscles: [.biceps], equipment: .kettlebell, movement: .compound, instructions: "Bend at hips, row kettlebell to hip with one arm, squeeze lat at top.", isUnilateral: true),

            // MARK: - Compound / Full Body (Bodyweight)
            Exercise(name: "Burpee", primaryMuscles: [.quadriceps], secondaryMuscles: [.chest, .shoulders, .abdominals], equipment: .bodyweight, movement: .compound, instructions: "Drop to push-up position, perform push-up, jump feet forward, explosively jump up.", isBodyweight: true),
            Exercise(name: "Bear Crawl", primaryMuscles: [.shoulders], secondaryMuscles: [.quadriceps, .abdominals], equipment: .bodyweight, movement: .compound, instructions: "On all fours with knees hovering, crawl forward alternating opposite hand and foot.", isBodyweight: true),

            // MARK: - EZ Bar
            Exercise(name: "EZ Bar Upright Row", primaryMuscles: [.shoulders], secondaryMuscles: [.biceps], equipment: .ezBar, movement: .compound, instructions: "Grip EZ bar with narrow grip, pull up along body to chin level, leading with elbows."),
            Exercise(name: "EZ Bar Spider Curl", primaryMuscles: [.biceps], secondaryMuscles: [], equipment: .ezBar, movement: .isolation, instructions: "Lie chest-down on incline bench, curl EZ bar with arms hanging straight down."),

            // MARK: - Resistance Band (Remaining)
            Exercise(name: "Resistance Band Face Pull", primaryMuscles: [.shoulders], secondaryMuscles: [.back], equipment: .resistanceBand, movement: .isolation, instructions: "Anchor band at face height, pull toward face externally rotating shoulders, squeeze rear delts."),
            Exercise(name: "Resistance Band Tricep Pushdown", primaryMuscles: [.triceps], secondaryMuscles: [], equipment: .resistanceBand, movement: .isolation, instructions: "Anchor band overhead, push down to full extension, squeeze triceps at bottom."),
            Exercise(name: "Resistance Band Deadlift", primaryMuscles: [.back, .hamstrings], secondaryMuscles: [.glutes], equipment: .resistanceBand, movement: .compound, instructions: "Stand on band, grip handles, hinge at hips then stand up extending hips and knees."),
        ]
    }
}
