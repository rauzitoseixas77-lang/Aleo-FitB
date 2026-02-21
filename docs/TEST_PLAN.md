# IronForge Test Plan

**Version:** 1.0
**Last Updated:** 2026-02-11
**Document Owner:** Engineering Team

---

## 1. Testing Strategy Overview

### Test Pyramid Distribution
- **Unit Tests (70%)**: Fast, isolated tests for business logic, algorithms, and data models
- **Integration Tests (20%)**: Test interactions between modules, data persistence, and API contracts
- **E2E/UI Tests (10%)**: Critical user journeys and visual regression tests

### Technology Stack
- **iOS**: XCTest + Swift Testing framework (swift-testing)
- **Backend**: Jest with Supertest for API testing
- **Mocking**: Manual mocks for HealthKit, StoreKit, external APIs
- **Code Coverage Target**: 80% for unit tests, 60% overall

### CI/CD Configuration

#### Option 1: Xcode Cloud
```yaml
# ci_workflows/test.xcode-workflow
name: Test Suite
trigger:
  - pull_request
  - branch: main
steps:
  - name: Run iOS Unit Tests
    scheme: IronForge
    platform: iOS Simulator 18.0
    device: iPhone 15 Pro
  - name: Run iOS UI Tests
    scheme: IronForgeUITests
    parallel: true
  - name: Backend Tests
    script: |
      cd backend
      npm ci
      npm test
```

#### Option 2: GitHub Actions
```yaml
# .github/workflows/test.yml
name: Test Suite
on: [pull_request, push]
jobs:
  ios-tests:
    runs-on: macos-14
    steps:
      - uses: actions/checkout@v4
      - name: Select Xcode 15.3
        run: sudo xcode-select -s /Applications/Xcode_15.3.app
      - name: Run Unit Tests
        run: |
          xcodebuild test \
            -scheme IronForge \
            -destination 'platform=iOS Simulator,name=iPhone 15 Pro' \
            -resultBundlePath TestResults
      - name: Run UI Tests
        run: |
          xcodebuild test \
            -scheme IronForgeUITests \
            -destination 'platform=iOS Simulator,name=iPhone 15 Pro' \
            -parallel-testing-enabled YES

  backend-tests:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: '20'
      - run: cd backend && npm ci
      - run: cd backend && npm test
```

---

## 2. iOS Unit Tests

### Workout Generation Engine

#### WG-01: Deterministic Output with Seeded RNG
```swift
func testDeterministicGenerationWithSeed() {
    let seed: UInt64 = 12345
    let config = WorkoutConfig(duration: 45, split: .pushPullLegs, equipment: .fullGym)

    let workout1 = WorkoutGenerator.generate(config: config, seed: seed)
    let workout2 = WorkoutGenerator.generate(config: config, seed: seed)

    XCTAssertEqual(workout1.exercises.map(\.id), workout2.exercises.map(\.id))
    XCTAssertEqual(workout1.exercises.map(\.sets), workout2.exercises.map(\.sets))
}
```

#### WG-02: Duration Scaling (15, 30, 45, 60, 90 min)
```swift
func testDurationScaling() {
    let durations = [15, 30, 45, 60, 90]
    let expectedExerciseCounts = [3, 5, 7, 9, 12]

    for (duration, expectedCount) in zip(durations, expectedExerciseCounts) {
        let config = WorkoutConfig(duration: duration, split: .fullBody, equipment: .fullGym)
        let workout = WorkoutGenerator.generate(config: config)

        XCTAssertEqual(workout.exercises.count, expectedCount,
                       "Expected \(expectedCount) exercises for \(duration)min workout")
        XCTAssertTrue(workout.estimatedDuration >= duration - 5 &&
                     workout.estimatedDuration <= duration + 5,
                     "Estimated duration should be within 5min of target")
    }
}
```

#### WG-03: Training Split Adherence
```swift
func testPushPullLegsSplit() {
    let config = WorkoutConfig(duration: 45, split: .pushPullLegs(.push), equipment: .fullGym)
    let workout = WorkoutGenerator.generate(config: config)

    let pushMuscles: Set<MuscleGroup> = [.chest, .shoulders, .triceps]
    for exercise in workout.exercises {
        XCTAssertTrue(pushMuscles.contains(exercise.primaryMuscle),
                     "\(exercise.name) should target push muscles")
    }
}

func testUpperLowerSplit() {
    let config = WorkoutConfig(duration: 45, split: .upperLower(.upper), equipment: .fullGym)
    let workout = WorkoutGenerator.generate(config: config)

    let upperMuscles: Set<MuscleGroup> = [.chest, .back, .shoulders, .biceps, .triceps]
    for exercise in workout.exercises {
        XCTAssertTrue(upperMuscles.contains(exercise.primaryMuscle))
    }
}

func testFullBodySplit() {
    let config = WorkoutConfig(duration: 60, split: .fullBody, equipment: .fullGym)
    let workout = WorkoutGenerator.generate(config: config)

    let targetedMuscles = Set(workout.exercises.map(\.primaryMuscle))
    XCTAssertGreaterThanOrEqual(targetedMuscles.count, 5,
                               "Full body should target at least 5 different muscle groups")
}
```

#### WG-04: Equipment Filtering
```swift
func testNoEquipmentFilter() {
    let config = WorkoutConfig(duration: 30, split: .fullBody, equipment: .none)
    let workout = WorkoutGenerator.generate(config: config)

    for exercise in workout.exercises {
        XCTAssertEqual(exercise.equipment, .bodyweight,
                      "\(exercise.name) should require no equipment")
    }
}

func testHomeGymFilter() {
    let homeEquipment: Set<EquipmentType> = [.dumbbells, .resistanceBands, .pullupBar]
    let config = WorkoutConfig(duration: 45, split: .fullBody, equipment: .homeGym(homeEquipment))
    let workout = WorkoutGenerator.generate(config: config)

    for exercise in workout.exercises {
        XCTAssertTrue(homeEquipment.contains(exercise.equipment) || exercise.equipment == .bodyweight,
                     "\(exercise.name) requires unavailable equipment")
    }
}

func testFullGymFilter() {
    let config = WorkoutConfig(duration: 60, split: .pushPullLegs(.pull), equipment: .fullGym)
    let workout = WorkoutGenerator.generate(config: config)

    // Should include exercises requiring barbells, cables, machines
    let equipmentTypes = Set(workout.exercises.map(\.equipment))
    XCTAssertTrue(equipmentTypes.count > 2, "Full gym should utilize diverse equipment")
}
```

#### WG-05: Recovery State Influence
```swift
func testRecoveryStateInfluence() {
    var recoveryState = RecoveryState()
    recoveryState.setFreshness(for: .chest, value: 30) // Very fatigued
    recoveryState.setFreshness(for: .back, value: 95) // Fresh

    let config = WorkoutConfig(duration: 45, split: .upperLower(.upper), equipment: .fullGym)
    let workout = WorkoutGenerator.generate(config: config, recoveryState: recoveryState)

    let chestVolume = workout.exercises.filter { $0.primaryMuscle == .chest }
                                       .reduce(0) { $0 + $1.sets }
    let backVolume = workout.exercises.filter { $0.primaryMuscle == .back }
                                      .reduce(0) { $0 + $1.sets }

    XCTAssertLessThan(chestVolume, backVolume,
                     "Fatigued chest should receive less volume than fresh back")
}
```

#### WG-06: Preference Signals
```swift
func testExcludeExercise() {
    var preferences = UserPreferences()
    preferences.excludedExercises.insert("Bench Press")

    let config = WorkoutConfig(duration: 45, split: .pushPullLegs(.push), equipment: .fullGym)
    let workout = WorkoutGenerator.generate(config: config, preferences: preferences)

    XCTAssertFalse(workout.exercises.contains(where: { $0.name == "Bench Press" }))
}

func testRecommendMore() {
    var preferences = UserPreferences()
    preferences.recommendMore.insert(.shoulders)

    let config = WorkoutConfig(duration: 45, split: .upperLower(.upper), equipment: .fullGym)
    let workout = WorkoutGenerator.generate(config: config, preferences: preferences)

    let shoulderExercises = workout.exercises.filter { $0.primaryMuscle == .shoulders }
    XCTAssertGreaterThanOrEqual(shoulderExercises.count, 2,
                               "Should include extra shoulder exercises based on preference")
}

func testRecommendLess() {
    var preferences = UserPreferences()
    preferences.recommendLess.insert(.abs)

    let config = WorkoutConfig(duration: 60, split: .fullBody, equipment: .fullGym)
    let workout = WorkoutGenerator.generate(config: config, preferences: preferences)

    let absExercises = workout.exercises.filter { $0.primaryMuscle == .abs }
    XCTAssertLessThanOrEqual(absExercises.count, 1,
                            "Should minimize abs exercises based on preference")
}
```

#### WG-07: Injury/Pregnancy Filters
```swift
func testInjuryFilter() {
    var healthRestrictions = HealthRestrictions()
    healthRestrictions.injuries = [.kneeInjury]

    let config = WorkoutConfig(duration: 45, split: .pushPullLegs(.legs), equipment: .fullGym)
    let workout = WorkoutGenerator.generate(config: config, restrictions: healthRestrictions)

    let unsafeExercises = ["Barbell Squat", "Bulgarian Split Squat", "Leg Press"]
    for exercise in workout.exercises {
        XCTAssertFalse(unsafeExercises.contains(exercise.name),
                      "\(exercise.name) is not recommended with knee injury")
    }
}

func testPregnancyFilter() {
    var healthRestrictions = HealthRestrictions()
    healthRestrictions.isPregnant = true
    healthRestrictions.trimester = .second

    let config = WorkoutConfig(duration: 30, split: .fullBody, equipment: .fullGym)
    let workout = WorkoutGenerator.generate(config: config, restrictions: healthRestrictions)

    let unsafeExercises = ["Decline Bench Press", "Hanging Leg Raises", "Barbell Deadlift"]
    for exercise in workout.exercises {
        XCTAssertFalse(unsafeExercises.contains(exercise.name))
        XCTAssertLessThanOrEqual(exercise.rpe ?? 0, 7,
                               "Pregnancy-safe exercises should not exceed RPE 7")
    }
}
```

#### WG-08: Circuit/Superset Grouping
```swift
func testCircuitGrouping() {
    let config = WorkoutConfig(duration: 30, split: .fullBody, equipment: .fullGym,
                              groupingStyle: .circuit)
    let workout = WorkoutGenerator.generate(config: config)

    XCTAssertTrue(workout.exercises.contains(where: { $0.grouping != nil }),
                 "Circuit style should create exercise groups")

    // Verify alternating muscle groups within circuits
    if let firstCircuit = workout.exercises.filter({ $0.grouping?.type == .circuit }).prefix(3) {
        let muscles = firstCircuit.map(\.primaryMuscle)
        XCTAssertEqual(Set(muscles).count, muscles.count,
                      "Circuit exercises should target different muscle groups")
    }
}

func testSupersetGrouping() {
    let config = WorkoutConfig(duration: 45, split: .pushPullLegs(.push), equipment: .fullGym,
                              groupingStyle: .superset)
    let workout = WorkoutGenerator.generate(config: config)

    let supersets = Dictionary(grouping: workout.exercises.filter { $0.grouping?.type == .superset },
                              by: { $0.grouping?.id })

    for (_, exercises) in supersets {
        XCTAssertEqual(exercises.count, 2, "Supersets should pair exactly 2 exercises")
        let muscles = exercises.map(\.primaryMuscle)
        XCTAssertNotEqual(muscles[0], muscles[1],
                         "Superset should pair antagonist or different muscle groups")
    }
}
```

#### WG-09: New User with No History
```swift
func testNewUserWorkout() {
    let userHistory = WorkoutHistory(totalSessions: 0, workouts: [])
    let config = WorkoutConfig(duration: 45, split: .fullBody, equipment: .fullGym)
    let workout = WorkoutGenerator.generate(config: config, history: userHistory)

    // Should prioritize compound movements for beginners
    let compoundExercises = ["Squat", "Bench Press", "Deadlift", "Overhead Press", "Row"]
    let workoutNames = workout.exercises.map(\.name)

    let compoundCount = workoutNames.filter { name in
        compoundExercises.contains(where: { name.contains($0) })
    }.count

    XCTAssertGreaterThanOrEqual(compoundCount, 3,
                               "New users should do at least 3 compound exercises")

    // Sets should be conservative for beginners
    for exercise in workout.exercises {
        XCTAssertLessThanOrEqual(exercise.sets, 3,
                               "Beginners should not exceed 3 sets per exercise")
    }
}
```

#### WG-10: Experienced User with 100+ Sessions
```swift
func testExperiencedUserWorkout() {
    var userHistory = WorkoutHistory(totalSessions: 150, workouts: [])
    // Populate with varied exercise history
    userHistory.exerciseFrequency["Bench Press"] = 45
    userHistory.exerciseFrequency["Squat"] = 40
    userHistory.exerciseFrequency["Deadlift"] = 35

    let config = WorkoutConfig(duration: 60, split: .pushPullLegs(.push), equipment: .fullGym)
    let workout = WorkoutGenerator.generate(config: config, history: userHistory)

    // Should include exercise variety
    let exerciseNames = workout.exercises.map(\.name)
    let uniqueExercises = Set(exerciseNames)
    XCTAssertEqual(exerciseNames.count, uniqueExercises.count,
                  "Experienced users should get diverse exercise selection")

    // Can handle higher volume
    let totalSets = workout.exercises.reduce(0) { $0 + $1.sets }
    XCTAssertGreaterThanOrEqual(totalSets, 20,
                               "Experienced users can handle 20+ total sets")
}
```

#### WG-11: Edge Case - Empty Equipment Profile
```swift
func testEmptyEquipmentProfile() {
    let config = WorkoutConfig(duration: 30, split: .fullBody, equipment: .homeGym([]))
    let workout = WorkoutGenerator.generate(config: config)

    // Should gracefully fall back to bodyweight exercises
    XCTAssertFalse(workout.exercises.isEmpty, "Should generate bodyweight workout")
    for exercise in workout.exercises {
        XCTAssertEqual(exercise.equipment, .bodyweight)
    }
}
```

#### WG-12: Edge Case - All Muscles Fatigued
```swift
func testAllMusclesFatigued() {
    var recoveryState = RecoveryState()
    for muscle in MuscleGroup.allCases {
        recoveryState.setFreshness(for: muscle, value: 25) // All very fatigued
    }

    let config = WorkoutConfig(duration: 45, split: .fullBody, equipment: .fullGym)
    let workout = WorkoutGenerator.generate(config: config, recoveryState: recoveryState)

    // Should still generate workout but with reduced volume and intensity
    XCTAssertFalse(workout.exercises.isEmpty)

    let totalSets = workout.exercises.reduce(0) { $0 + $1.sets }
    XCTAssertLessThan(totalSets, 15, "Should reduce volume when all muscles fatigued")

    for exercise in workout.exercises {
        XCTAssertLessThanOrEqual(exercise.rpe ?? 0, 6,
                               "Should recommend low intensity when fatigued")
    }
}
```

---

### Recovery Model

#### RM-01: Freshness Decay Over Time
```swift
func testFreshnessDecay() {
    var recovery = RecoveryState()
    recovery.setFreshness(for: .chest, value: 40) // Post-workout fatigue
    recovery.timestamp = Date()

    let decayTests: [(hours: TimeInterval, expectedMin: Double)] = [
        (0, 35),   // Immediate: should be ~40
        (12, 42),  // 12h: some recovery
        (24, 50),  // 24h: moderate recovery
        (48, 70),  // 48h: substantial recovery
        (72, 85)   // 72h: near full recovery
    ]

    for (hours, expectedMin) in decayTests {
        let futureDate = recovery.timestamp.addingTimeInterval(hours * 3600)
        let currentFreshness = recovery.calculateCurrentFreshness(for: .chest, at: futureDate)

        XCTAssertGreaterThanOrEqual(currentFreshness, expectedMin,
                                   "After \(hours)h, freshness should be at least \(expectedMin)")
    }
}
```

#### RM-02: Stimulus Effect on Freshness
```swift
func testStimulusEffect() {
    let stimulusLevels: [(volume: Int, expectedFreshness: ClosedRange<Double>)] = [
        (6, 70...80),   // Light: 6 sets
        (12, 50...65),  // Moderate: 12 sets
        (24, 25...40)   // Heavy: 24 sets
    ]

    for (volume, expectedRange) in stimulusLevels {
        var recovery = RecoveryState()
        recovery.setFreshness(for: .quadriceps, value: 100) // Start fresh

        recovery.applyWorkoutStimulus(muscle: .quadriceps, sets: volume, rpe: 8)

        let newFreshness = recovery.getFreshness(for: .quadriceps)
        XCTAssertTrue(expectedRange.contains(newFreshness),
                     "\(volume) sets should result in freshness within \(expectedRange), got \(newFreshness)")
    }
}
```

#### RM-03: Manual Adjustment Bounds
```swift
func testManualAdjustmentClamping() {
    var recovery = RecoveryState()

    // Test upper bound
    recovery.setFreshness(for: .biceps, value: 150)
    XCTAssertEqual(recovery.getFreshness(for: .biceps), 100,
                  "Freshness should be clamped to 100 maximum")

    // Test lower bound
    recovery.setFreshness(for: .triceps, value: -20)
    XCTAssertEqual(recovery.getFreshness(for: .triceps), 0,
                  "Freshness should be clamped to 0 minimum")

    // Test valid range
    recovery.setFreshness(for: .shoulders, value: 55)
    XCTAssertEqual(recovery.getFreshness(for: .shoulders), 55)
}
```

#### RM-04: Independent Muscle Group Recovery
```swift
func testIndependentRecovery() {
    var recovery = RecoveryState()

    // Fatigue chest and shoulders
    recovery.applyWorkoutStimulus(muscle: .chest, sets: 16, rpe: 9)
    recovery.applyWorkoutStimulus(muscle: .shoulders, sets: 12, rpe: 8)

    let chestFreshness = recovery.getFreshness(for: .chest)
    let shouldersFreshness = recovery.getFreshness(for: .shoulders)
    let backFreshness = recovery.getFreshness(for: .back)

    // Chest and shoulders should be fatigued
    XCTAssertLessThan(chestFreshness, 50)
    XCTAssertLessThan(shouldersFreshness, 50)

    // Back should remain at baseline (100)
    XCTAssertEqual(backFreshness, 100, "Untrained muscles should remain fresh")

    // Verify different recovery rates
    XCTAssertNotEqual(chestFreshness, shouldersFreshness,
                     "Different training stimuli should result in different freshness values")
}
```

---

### Plate Calculator

#### PC-01: Standard Plate Set (lbs)
```swift
func testStandardPlatesLbs() {
    let calculator = PlateCalculator(unit: .lbs, barWeight: 45)
    calculator.availablePlates = [45, 25, 10, 5, 2.5]

    let result = calculator.calculate(targetWeight: 225)

    XCTAssertEqual(result.targetWeight, 225)
    XCTAssertEqual(result.platesPerSide, [45: 2, 25: 0, 10: 0, 5: 0, 2.5: 0])
    XCTAssertEqual(result.actualWeight, 225)
}

func testComplexLoadLbs() {
    let calculator = PlateCalculator(unit: .lbs, barWeight: 45)
    calculator.availablePlates = [45, 25, 10, 5, 2.5]

    let result = calculator.calculate(targetWeight: 187.5)

    XCTAssertEqual(result.platesPerSide, [45: 1, 25: 1, 10: 1, 5: 0, 2.5: 1])
    XCTAssertEqual(result.actualWeight, 187.5)
}
```

#### PC-02: Kilogram Plates
```swift
func testKilogramPlates() {
    let calculator = PlateCalculator(unit: .kg, barWeight: 20)
    calculator.availablePlates = [20, 10, 5, 2.5, 1.25]

    let result = calculator.calculate(targetWeight: 100)

    XCTAssertEqual(result.platesPerSide, [20: 2, 10: 0, 5: 0, 2.5: 0, 1.25: 0])
    XCTAssertEqual(result.actualWeight, 100)
}
```

#### PC-03: Limited Inventory
```swift
func testLimitedInventory() {
    let calculator = PlateCalculator(unit: .lbs, barWeight: 45)
    calculator.availablePlates = [45, 10] // Only 45s and 10s

    let result = calculator.calculate(targetWeight: 185)

    // Best achievable: 45 (bar) + 2x45 + 2x25 = 185, but no 25s available
    // Should get: 45 + 2x45 + 2x10 = 155 or 45 + 2x45 + 4x10 = 175
    XCTAssertTrue([155, 175].contains(result.actualWeight))
    XCTAssertLessThanOrEqual(abs(result.actualWeight - 185), 15,
                            "Should get within 15 lbs with limited inventory")
}
```

#### PC-04: Odd Target Weight
```swift
func testOddTargetWeight() {
    let calculator = PlateCalculator(unit: .lbs, barWeight: 45)
    calculator.availablePlates = [45, 25, 10, 5, 2.5]

    let result = calculator.calculate(targetWeight: 137) // Not evenly divisible

    // Should round to nearest achievable (135 or 140)
    XCTAssertTrue([135, 140].contains(result.actualWeight))
    XCTAssertLessThanOrEqual(abs(result.actualWeight - 137), 2.5)
}
```

#### PC-05: Zero/Negative Input
```swift
func testInvalidInput() {
    let calculator = PlateCalculator(unit: .lbs, barWeight: 45)

    let zeroResult = calculator.calculate(targetWeight: 0)
    XCTAssertEqual(zeroResult.actualWeight, 45, "Should return bar weight only")
    XCTAssertTrue(zeroResult.platesPerSide.isEmpty)

    let negativeResult = calculator.calculate(targetWeight: -50)
    XCTAssertEqual(negativeResult.actualWeight, 45)
    XCTAssertTrue(negativeResult.platesPerSide.isEmpty)
}
```

#### PC-06: Weight Less Than Bar Weight
```swift
func testWeightLessThanBar() {
    let calculator = PlateCalculator(unit: .lbs, barWeight: 45)

    let result = calculator.calculate(targetWeight: 30)

    XCTAssertEqual(result.actualWeight, 45, "Cannot load less than bar weight")
    XCTAssertTrue(result.platesPerSide.isEmpty)
    XCTAssertTrue(result.warning == "Target weight is less than bar weight")
}
```

#### PC-07: Collar Weight Inclusion
```swift
func testCollarWeightInclusion() {
    let calculator = PlateCalculator(unit: .lbs, barWeight: 45, collarWeight: 5)
    calculator.availablePlates = [45, 25, 10, 5, 2.5]

    let result = calculator.calculate(targetWeight: 225)

    // Total = bar (45) + collars (5) + plates
    // Need 175 lbs from plates (87.5 per side)
    XCTAssertEqual(result.actualWeight, 225)
}
```

#### PC-08: Empty Inventory
```swift
func testEmptyInventory() {
    let calculator = PlateCalculator(unit: .lbs, barWeight: 45)
    calculator.availablePlates = []

    let result = calculator.calculate(targetWeight: 135)

    XCTAssertEqual(result.actualWeight, 45, "Should return bar weight only")
    XCTAssertTrue(result.platesPerSide.isEmpty)
    XCTAssertEqual(result.warning, "No plates available")
}
```

---

### Streak/Targets Calculation

#### ST-01: Streak Start on First Qualifying Week
```swift
func testStreakStart() {
    var calculator = StreakCalculator(weeklySetTarget: 50)

    // User completes 60 sets in week 1
    calculator.recordWeek(startDate: Date(), totalSets: 60)

    XCTAssertEqual(calculator.currentStreak, 1)
    XCTAssertEqual(calculator.longestStreak, 1)
}
```

#### ST-02: Streak Break on Missed Week
```swift
func testStreakBreak() {
    var calculator = StreakCalculator(weeklySetTarget: 50)

    let week1 = Date()
    let week2 = Calendar.current.date(byAdding: .day, value: 7, to: week1)!
    let week3 = Calendar.current.date(byAdding: .day, value: 14, to: week1)!

    calculator.recordWeek(startDate: week1, totalSets: 60)
    calculator.recordWeek(startDate: week2, totalSets: 40) // Below target
    calculator.recordWeek(startDate: week3, totalSets: 55)

    XCTAssertEqual(calculator.currentStreak, 1, "Streak should reset after missed week")
    XCTAssertEqual(calculator.longestStreak, 1)
}
```

#### ST-03: Weekly Boundary Configuration
```swift
func testWeeklyBoundarySundayStart() {
    let calculator = StreakCalculator(weeklySetTarget: 50, weekStartsOn: .sunday)

    let sunday = DateComponents(calendar: .current, year: 2026, month: 2, weekday: 1).date!
    let monday = Calendar.current.date(byAdding: .day, value: 1, to: sunday)!

    XCTAssertTrue(calculator.isStartOfWeek(date: sunday))
    XCTAssertFalse(calculator.isStartOfWeek(date: monday))
}

func testWeeklyBoundaryMondayStart() {
    let calculator = StreakCalculator(weeklySetTarget: 50, weekStartsOn: .monday)

    let monday = DateComponents(calendar: .current, year: 2026, month: 2, weekday: 2).date!
    let tuesday = Calendar.current.date(byAdding: .day, value: 1, to: monday)!

    XCTAssertTrue(calculator.isStartOfWeek(date: monday))
    XCTAssertFalse(calculator.isStartOfWeek(date: tuesday))
}
```

#### ST-04: Weekly Set Targets from Plan
```swift
func testWeeklySetTargetsCalculation() {
    // User has 4-day plan, 6 exercises per workout, 3 sets each
    let plan = WorkoutPlan(sessionsPerWeek: 4, exercisesPerSession: 6, setsPerExercise: 3)

    let calculator = StreakCalculator(from: plan)

    XCTAssertEqual(calculator.weeklySetTarget, 72, "4 sessions × 6 exercises × 3 sets = 72")
}
```

#### ST-05: Milestone Triggers
```swift
func testMilestoneTriggers() {
    var tracker = MilestoneTracker()

    let milestones = [10, 25, 50, 100, 250, 500, 750, 1000]

    for (index, milestone) in milestones.enumerated() {
        let previousCount = index > 0 ? milestones[index - 1] : 0

        // Simulate reaching milestone
        let achieved = tracker.checkMilestone(totalWorkouts: milestone)

        XCTAssertNotNil(achieved, "Should trigger milestone at \(milestone) workouts")
        XCTAssertEqual(achieved?.count, milestone)

        // Should not re-trigger
        let reTrigger = tracker.checkMilestone(totalWorkouts: milestone)
        XCTAssertNil(reTrigger, "Should not re-trigger same milestone")

        // Should not trigger between milestones
        let between = tracker.checkMilestone(totalWorkouts: previousCount + 5)
        XCTAssertNil(between)
    }
}
```

---

### Timer/Pause Logic

#### TM-01: Rest Timer Countdown Accuracy
```swift
func testRestTimerCountdown() async {
    let timer = RestTimer(duration: 90) // 90 seconds

    timer.start()

    // Wait 1 second
    try? await Task.sleep(nanoseconds: 1_000_000_000)

    let remaining = timer.remainingTime
    XCTAssertTrue(remaining >= 88 && remaining <= 90,
                 "After 1s, should have 88-90s remaining, got \(remaining)")

    timer.stop()
}
```

#### TM-02: Pause State Persistence
```swift
func testPauseStatePersistence() {
    let session = WorkoutSession(workout: sampleWorkout)
    session.start()

    // Complete one set and start rest timer
    session.logSet(exerciseId: "ex1", weight: 135, reps: 10)

    // Pause workout
    session.pause()
    XCTAssertTrue(session.isPaused)
    XCTAssertNotNil(session.pausedAt)

    // Simulate app background/foreground
    let encoded = try! JSONEncoder().encode(session)
    let restored = try! JSONDecoder().decode(WorkoutSession.self, from: encoded)

    XCTAssertTrue(restored.isPaused)
    XCTAssertEqual(restored.pausedAt, session.pausedAt)
}
```

#### TM-03: Auto-Finish After 3 Hours Paused
```swift
func testAutoFinishAfterLongPause() {
    let session = WorkoutSession(workout: sampleWorkout)
    session.start()
    session.pause()

    // Simulate 3 hours passing
    session.pausedAt = Date().addingTimeInterval(-3 * 3600 - 60) // 3h1m ago

    let shouldAutoFinish = session.shouldAutoFinish()

    XCTAssertTrue(shouldAutoFinish, "Should auto-finish after 3 hours paused")
    XCTAssertEqual(session.autoFinishReason, .abandonedSession)
}
```

#### TM-04: RiR Prompt Trigger Conditions
```swift
func testRiRPromptTrigger() {
    let session = WorkoutSession(workout: sampleWorkout)
    session.start()

    // First set - should not prompt
    session.logSet(exerciseId: "ex1", weight: 135, reps: 10)
    XCTAssertFalse(session.shouldPromptForRiR)

    // Second set - should not prompt
    session.logSet(exerciseId: "ex1", weight: 135, reps: 9)
    XCTAssertFalse(session.shouldPromptForRiR)

    // Third set (last set) - should prompt
    session.logSet(exerciseId: "ex1", weight: 135, reps: 8)
    XCTAssertTrue(session.shouldPromptForRiR,
                 "Should prompt for RiR on last set of exercise")
}
```

---

### Persistence (SwiftData)

#### PD-01: Model CRUD Operations
```swift
@MainActor
func testWorkoutSessionCRUD() async throws {
    let container = try ModelContainer(for: WorkoutSession.self, configurations: .init(isStoredInMemoryOnly: true))
    let context = container.mainContext

    // Create
    let session = WorkoutSession(id: UUID(), startedAt: Date(), workout: sampleWorkout)
    context.insert(session)
    try context.save()

    // Read
    let fetchDescriptor = FetchDescriptor<WorkoutSession>()
    let sessions = try context.fetch(fetchDescriptor)
    XCTAssertEqual(sessions.count, 1)
    XCTAssertEqual(sessions.first?.id, session.id)

    // Update
    session.completedAt = Date()
    try context.save()

    let updated = try context.fetch(fetchDescriptor).first
    XCTAssertNotNil(updated?.completedAt)

    // Delete
    context.delete(session)
    try context.save()

    let deleted = try context.fetch(fetchDescriptor)
    XCTAssertEqual(deleted.count, 0)
}
```

#### PD-02: Migration Paths
```swift
func testMigrationFromV1ToV2() throws {
    // V1 schema: WorkoutSession without `pausedAt` field
    let v1Container = try ModelContainer(
        for: WorkoutSessionV1.self,
        configurations: .init(isStoredInMemoryOnly: true)
    )

    // Create V1 data
    let v1Session = WorkoutSessionV1(id: UUID(), startedAt: Date())
    v1Container.mainContext.insert(v1Session)
    try v1Container.mainContext.save()

    // Perform migration
    let migrationPlan = MigrationPlan(from: SchemaV1.self, to: SchemaV2.self)

    // Load with V2 schema
    let v2Container = try ModelContainer(
        for: WorkoutSession.self,
        migrationPlan: migrationPlan
    )

    let descriptor = FetchDescriptor<WorkoutSession>()
    let v2Sessions = try v2Container.mainContext.fetch(descriptor)

    XCTAssertEqual(v2Sessions.count, 1)
    XCTAssertNotNil(v2Sessions.first?.id)
    XCTAssertNil(v2Sessions.first?.pausedAt, "New field should default to nil")
}
```

#### PD-03: Data Integrity After Crash Simulation
```swift
func testDataIntegrityAfterCrash() async throws {
    let container = try ModelContainer(for: WorkoutSession.self)
    let context = container.mainContext

    // Start writing data
    let session = WorkoutSession(workout: sampleWorkout)
    session.start()
    context.insert(session)
    try context.save()

    // Add partial data (simulate crash during write)
    session.logSet(exerciseId: "ex1", weight: 135, reps: 10)
    // DON'T save

    // Simulate crash and restart
    let newContainer = try ModelContainer(for: WorkoutSession.self)
    let newContext = newContainer.mainContext

    let descriptor = FetchDescriptor<WorkoutSession>()
    let recovered = try newContext.fetch(descriptor)

    XCTAssertEqual(recovered.count, 1, "Session should be recovered")
    XCTAssertEqual(recovered.first?.loggedSets.count, 0,
                  "Unsaved set should not appear after crash")
}
```

---

## 3. iOS Integration Tests

### INT-01: Onboarding Flow Saves Correct Plan Settings
```swift
func testOnboardingFlowPersistence() async throws {
    let coordinator = OnboardingCoordinator()

    // Simulate user selections
    coordinator.selectExperience(.intermediate)
    coordinator.selectGoal(.buildMuscle)
    coordinator.selectSchedule(daysPerWeek: 4)
    coordinator.selectSplit(.pushPullLegs)
    coordinator.selectEquipment([.barbell, .dumbbells, .cables])

    // Complete onboarding
    try await coordinator.complete()

    // Verify plan saved
    let plan = try await PlanRepository.shared.getCurrentPlan()

    XCTAssertEqual(plan.daysPerWeek, 4)
    XCTAssertEqual(plan.split, .pushPullLegs)
    XCTAssertEqual(plan.equipment.count, 3)
    XCTAssertTrue(plan.equipment.contains(.barbell))
}
```

### INT-02: Workout Generation → Session Creation → Log Flow
```swift
func testFullWorkoutFlow() async throws {
    // Generate workout
    let config = WorkoutConfig(duration: 45, split: .pushPullLegs(.push), equipment: .fullGym)
    let workout = WorkoutGenerator.generate(config: config)

    XCTAssertFalse(workout.exercises.isEmpty)

    // Create session
    let session = WorkoutSession(workout: workout)
    session.start()

    XCTAssertNotNil(session.startedAt)
    XCTAssertNil(session.completedAt)

    // Log sets for each exercise
    for exercise in workout.exercises {
        for setNumber in 1...exercise.sets {
            session.logSet(
                exerciseId: exercise.id,
                weight: 100,
                reps: 10,
                rir: setNumber == exercise.sets ? 2 : nil
            )
        }
    }

    // Complete workout
    session.complete()

    XCTAssertNotNil(session.completedAt)
    XCTAssertEqual(session.loggedSets.count, workout.exercises.reduce(0) { $0 + $1.sets })

    // Verify saved to history
    let history = try await WorkoutRepository.shared.fetchHistory()
    XCTAssertTrue(history.contains(where: { $0.id == session.id }))
}
```

### INT-03: HealthKit Mock Write/Read Cycle
```swift
func testHealthKitIntegration() async throws {
    let healthKit = MockHealthKitStore()
    let exporter = HealthKitExporter(store: healthKit)

    // Create completed workout
    let session = WorkoutSession(workout: sampleWorkout)
    session.start()
    session.completedAt = Date()
    session.totalEnergyBurned = 350 // kcal

    // Export to HealthKit
    try await exporter.export(session)

    // Verify workout saved
    let savedWorkouts = healthKit.savedWorkouts
    XCTAssertEqual(savedWorkouts.count, 1)

    let workout = savedWorkouts.first!
    XCTAssertEqual(workout.workoutActivityType, .traditionalStrengthTraining)
    XCTAssertEqual(workout.duration, session.duration, accuracy: 1.0)
    XCTAssertEqual(workout.totalEnergyBurned?.doubleValue(for: .kilocalorie()), 350, accuracy: 1.0)
}
```

### INT-04: Subscription State Gating
```swift
func testSubscriptionGating() async throws {
    let subscriptionManager = MockSubscriptionManager()

    // Free user
    subscriptionManager.entitlementStatus = .free

    let featureGate = FeatureGate(subscriptionManager: subscriptionManager)

    XCTAssertTrue(featureGate.canAccessFeature(.basicWorkoutGeneration))
    XCTAssertFalse(featureGate.canAccessFeature(.advancedWorkoutCustomization))
    XCTAssertFalse(featureGate.canAccessFeature(.unlimitedWorkoutHistory))

    // Premium user
    subscriptionManager.entitlementStatus = .premium

    XCTAssertTrue(featureGate.canAccessFeature(.advancedWorkoutCustomization))
    XCTAssertTrue(featureGate.canAccessFeature(.unlimitedWorkoutHistory))
}
```

### INT-05: Deep Link Resolution → Navigation
```swift
func testDeepLinkNavigation() async throws {
    let coordinator = AppCoordinator()

    // Test workout detail deep link
    let workoutURL = URL(string: "ironforge://workout/abc-123")!
    try await coordinator.handle(deepLink: workoutURL)

    XCTAssertTrue(coordinator.currentScreen is WorkoutDetailView)
    XCTAssertEqual((coordinator.currentScreen as? WorkoutDetailView)?.workoutId, "abc-123")

    // Test shared workout deep link
    let sharedURL = URL(string: "ironforge://shared/def-456")!
    try await coordinator.handle(deepLink: sharedURL)

    XCTAssertTrue(coordinator.currentScreen is SharedWorkoutView)
}
```

---

## 4. iOS UI Tests (XCUITest)

### Happy Path: Complete Onboarding → First Workout

```swift
func testHappyPathFirstWorkout() throws {
    let app = XCUIApplication()
    app.launch()

    // 1. Launch → Complete onboarding → Land on Workout tab
    XCTAssertTrue(app.staticTexts["Welcome to IronForge"].waitForExistence(timeout: 5))

    app.buttons["Get Started"].tap()

    // Experience level
    app.buttons["Intermediate"].tap()
    app.buttons["Next"].tap()

    // Goal selection
    app.buttons["Build Muscle"].tap()
    app.buttons["Next"].tap()

    // Schedule
    app.buttons["4 days/week"].tap()
    app.buttons["Next"].tap()

    // Split
    app.buttons["Push/Pull/Legs"].tap()
    app.buttons["Next"].tap()

    // Equipment
    app.buttons["Full Gym"].tap()
    app.buttons["Complete Setup"].tap()

    // Should land on Workout tab
    XCTAssertTrue(app.tabBars.buttons["Workout"].isSelected)
    XCTAssertTrue(app.staticTexts["Today's Workout"].exists)

    // 2. View suggested workout → Tap "Start Workout"
    let workoutCard = app.scrollViews.firstMatch
    XCTAssertTrue(workoutCard.exists)

    app.buttons["Start Workout"].tap()

    // Should see first exercise
    let firstExercise = app.staticTexts.matching(identifier: "exerciseName").firstMatch
    XCTAssertTrue(firstExercise.exists)

    // 3. Log 3 sets on first exercise → Verify rest timer appears
    for setNumber in 1...3 {
        // Enter weight
        app.textFields["weightInput"].tap()
        app.textFields["weightInput"].typeText("135")

        // Enter reps
        app.textFields["repsInput"].tap()
        app.textFields["repsInput"].typeText("10")

        // Log set
        app.buttons["Log Set"].tap()

        // Verify set logged
        let setRow = app.staticTexts["Set \(setNumber): 135 lb × 10"]
        XCTAssertTrue(setRow.exists)

        // Rest timer should appear after each set
        if setNumber < 3 {
            XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Rest:'")).firstMatch.exists)
        }
    }

    // Move to next exercise
    app.buttons["Next Exercise"].tap()

    // Log remaining exercises (simplified for test)
    let exerciseCount = app.scrollViews["exerciseList"].children(matching: .any).count
    for _ in 2...exerciseCount {
        for _ in 1...3 {
            app.textFields["weightInput"].tap()
            app.typeText("95")
            app.textFields["repsInput"].tap()
            app.typeText("12")
            app.buttons["Log Set"].tap()
        }

        if app.buttons["Next Exercise"].exists {
            app.buttons["Next Exercise"].tap()
        }
    }

    // 4. Complete all exercises → See workout summary
    app.buttons["Finish Workout"].tap()

    XCTAssertTrue(app.staticTexts["Workout Complete!"].waitForExistence(timeout: 3))
    XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Total Sets:'")).firstMatch.exists)
    XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Duration:'")).firstMatch.exists)

    app.buttons["Done"].tap()

    // 5. Navigate to Log tab → Verify workout appears in history
    app.tabBars.buttons["Log"].tap()

    let todaySection = app.staticTexts["Today"]
    XCTAssertTrue(todaySection.exists)

    let workoutEntry = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Push'")).firstMatch
    XCTAssertTrue(workoutEntry.exists)

    // 6. Navigate to Body tab → Verify recovery state updated
    app.tabBars.buttons["Body"].tap()

    // Should see muscle groups with updated freshness
    let chestMuscle = app.staticTexts["Chest"]
    XCTAssertTrue(chestMuscle.exists)

    // Freshness indicator should show reduced recovery for trained muscles
    let chestFreshness = app.progressIndicators["chestFreshness"]
    XCTAssertTrue(chestFreshness.exists)
    XCTAssertLessThan(chestFreshness.value as! Double, 0.7,
                     "Chest freshness should be reduced after push workout")
}
```

### UI-01: Swap Panel Changes Workout
```swift
func testSwapPanelChanges() throws {
    let app = XCUIApplication()
    app.launchArguments = ["UI-TESTING", "SKIP-ONBOARDING"]
    app.launch()

    app.tabBars.buttons["Workout"].tap()

    let originalWorkout = app.staticTexts.matching(identifier: "workoutTitle").firstMatch.label

    // Tap swap button
    app.buttons["Swap Workout"].tap()

    // Should show swap options
    XCTAssertTrue(app.sheets["Swap Workout"].exists)

    // Select different split
    app.buttons["Generate Pull Workout"].tap()

    // Wait for new workout
    XCTAssertTrue(app.staticTexts["workoutTitle"].waitForExistence(timeout: 3))

    let newWorkout = app.staticTexts.matching(identifier: "workoutTitle").firstMatch.label
    XCTAssertNotEqual(originalWorkout, newWorkout)
}
```

### UI-02: Plate Calculator Shows Correct Plates
```swift
func testPlateCalculator() throws {
    let app = XCUIApplication()
    app.launchArguments = ["UI-TESTING", "SKIP-ONBOARDING"]
    app.launch()

    // Start a workout
    app.tabBars.buttons["Workout"].tap()
    app.buttons["Start Workout"].tap()

    // Tap plate calculator button
    app.buttons["plateCalculator"].tap()

    // Should show calculator sheet
    XCTAssertTrue(app.sheets["Plate Calculator"].exists)

    // Enter target weight
    app.textFields["targetWeight"].tap()
    app.typeText("225")

    // Should show plates needed
    let result = app.staticTexts["2 × 45 lb"]
    XCTAssertTrue(result.exists)

    app.buttons["Done"].tap()
}
```

### UI-03: Settings Changes Persist After Restart
```swift
func testSettingsPersistence() throws {
    let app = XCUIApplication()
    app.launch()

    // Navigate to settings
    app.tabBars.buttons["Settings"].tap()

    // Change units to kg
    app.buttons["Units"].tap()
    app.buttons["Kilograms"].tap()
    app.navigationBars.buttons["Back"].tap()

    // Change rest timer default
    app.buttons["Rest Timer"].tap()
    app.textFields["defaultRestTime"].tap()
    app.textFields["defaultRestTime"].typeText("120")
    app.navigationBars.buttons["Back"].tap()

    // Terminate and relaunch
    app.terminate()
    app.launch()

    // Verify settings persisted
    app.tabBars.buttons["Settings"].tap()
    app.buttons["Units"].tap()
    XCTAssertTrue(app.buttons["Kilograms"].isSelected)

    app.navigationBars.buttons["Back"].tap()
    app.buttons["Rest Timer"].tap()
    XCTAssertEqual(app.textFields["defaultRestTime"].value as! String, "120")
}
```

### UI-04: Accessibility - VoiceOver Navigation
```swift
func testVoiceOverNavigation() throws {
    let app = XCUIApplication()
    app.launchArguments = ["UI-TESTING", "SKIP-ONBOARDING"]
    app.launch()

    // Enable VoiceOver simulation
    app.accessibilityActivationPoint = CGPoint(x: 0, y: 0)

    // Tab bar should have proper labels
    let workoutTab = app.tabBars.buttons["Workout"]
    XCTAssertEqual(workoutTab.label, "Workout")
    XCTAssertTrue(workoutTab.isAccessibilityElement)

    // Navigate to workout
    workoutTab.tap()
    app.buttons["Start Workout"].tap()

    // Exercise elements should have descriptive labels
    let exerciseName = app.staticTexts.matching(identifier: "exerciseName").firstMatch
    XCTAssertTrue(exerciseName.isAccessibilityElement)
    XCTAssertFalse(exerciseName.label.isEmpty)

    // Input fields should have labels and hints
    let weightInput = app.textFields["weightInput"]
    XCTAssertTrue(weightInput.isAccessibilityElement)
    XCTAssertEqual(weightInput.accessibilityLabel, "Weight")
    XCTAssertEqual(weightInput.accessibilityHint, "Enter the weight for this set")
}
```

### UI-05: Dynamic Type Support
```swift
func testDynamicTypeSupport() throws {
    let app = XCUIApplication()
    app.launchArguments = ["UI-TESTING", "SKIP-ONBOARDING"]

    // Set accessibility size (xxxLarge)
    UIApplication.shared.preferredContentSizeCategory = .accessibilityExtraExtraExtraLarge

    app.launch()

    // Navigate to workout detail
    app.tabBars.buttons["Workout"].tap()
    app.buttons["Start Workout"].tap()

    // Verify text is readable and doesn't clip
    let exerciseName = app.staticTexts.matching(identifier: "exerciseName").firstMatch
    XCTAssertTrue(exerciseName.exists)

    let frame = exerciseName.frame
    XCTAssertGreaterThan(frame.height, 40, "Text should scale up with Dynamic Type")

    // Buttons should remain tappable
    let logButton = app.buttons["Log Set"]
    XCTAssertTrue(logButton.isHittable)
    XCTAssertGreaterThan(logButton.frame.height, 44, "Button should meet minimum tap target size")
}
```

---

## 5. iOS Performance Tests

### PERF-01: App Launch Time
```swift
func testAppLaunchPerformance() throws {
    measure(metrics: [XCTApplicationLaunchMetric()]) {
        XCUIApplication().launch()
    }

    // Assert launch time < 2 seconds in XCTest results
}
```

### PERF-02: Workout Generation Speed
```swift
func testWorkoutGenerationPerformance() throws {
    let config = WorkoutConfig(duration: 45, split: .pushPullLegs(.push), equipment: .fullGym)

    measure {
        _ = WorkoutGenerator.generate(config: config)
    }

    // Baseline: should complete in < 0.5s
}
```

### PERF-03: Scroll Performance (60fps)
```swift
func testExerciseListScrollPerformance() throws {
    let app = XCUIApplication()
    app.launch()

    app.tabBars.buttons["Log"].tap()

    let scrollView = app.scrollViews.firstMatch

    let scrollMetric = XCTOSSignpostMetric.scrollDecelerationMetric

    measure(metrics: [scrollMetric]) {
        scrollView.swipeUp(velocity: .fast)
        scrollView.swipeDown(velocity: .fast)
    }

    // Should maintain 60fps during scroll
}
```

### PERF-04: Memory Leak Detection
```swift
func testWorkoutSessionMemoryLeaks() throws {
    let app = XCUIApplication()
    app.launch()

    // Start workout
    app.tabBars.buttons["Workout"].tap()
    app.buttons["Start Workout"].tap()

    // Log multiple sets
    for _ in 1...50 {
        app.textFields["weightInput"].tap()
        app.typeText("135")
        app.textFields["repsInput"].tap()
        app.typeText("10")
        app.buttons["Log Set"].tap()
    }

    // Run Instruments memory profile
    // Verify no leaked WorkoutSession or Exercise objects
    // This test requires manual Instruments analysis
}
```

---

## 6. Backend Unit Tests (Jest)

### BE-01: Share Link Creation with Valid Payload
```typescript
describe('Share Link API', () => {
  test('creates share link with valid workout payload', async () => {
    const payload = {
      workout: {
        name: 'Push Day A',
        exercises: [
          { name: 'Bench Press', sets: 4, reps: 8, weight: 185 },
          { name: 'Overhead Press', sets: 3, reps: 10, weight: 95 }
        ]
      },
      expiresInHours: 168 // 7 days
    };

    const result = await shareService.createLink(payload);

    expect(result.id).toBeDefined();
    expect(result.shortCode).toHaveLength(8);
    expect(result.url).toContain(`/shared/${result.shortCode}`);
    expect(result.expiresAt).toBeDefined();
  });
});
```

### BE-02: Share Link Creation with Invalid Payload
```typescript
describe('Share Link Validation', () => {
  test('rejects empty workout', async () => {
    const payload = {
      workout: { exercises: [] }
    };

    await expect(shareService.createLink(payload))
      .rejects.toThrow('Workout must contain at least one exercise');
  });

  test('rejects invalid expiry', async () => {
    const payload = {
      workout: { name: 'Test', exercises: [{ name: 'Squat', sets: 3 }] },
      expiresInHours: 1000 // Max 720 hours (30 days)
    };

    await expect(shareService.createLink(payload))
      .rejects.toThrow('Expiry cannot exceed 30 days');
  });

  test('rejects malformed exercise data', async () => {
    const payload = {
      workout: {
        exercises: [{ name: 'Bench', sets: -1 }] // Invalid negative sets
      }
    };

    await expect(shareService.createLink(payload))
      .rejects.toThrow('Sets must be a positive number');
  });
});
```

### BE-03: Share Link Resolution
```typescript
describe('Share Link Resolution', () => {
  test('resolves valid share link', async () => {
    const created = await shareService.createLink({
      workout: { name: 'Test', exercises: [{ name: 'Squat', sets: 3 }] }
    });

    const resolved = await shareService.resolve(created.shortCode);

    expect(resolved).toBeDefined();
    expect(resolved.workout.name).toBe('Test');
    expect(resolved.workout.exercises).toHaveLength(1);
  });

  test('returns null for expired link', async () => {
    const created = await shareService.createLink({
      workout: { name: 'Test', exercises: [{ name: 'Squat', sets: 3 }] },
      expiresInHours: -1 // Already expired
    });

    const resolved = await shareService.resolve(created.shortCode);

    expect(resolved).toBeNull();
  });

  test('returns null for non-existent link', async () => {
    const resolved = await shareService.resolve('INVALID1');

    expect(resolved).toBeNull();
  });
});
```

### BE-04: Report Preference CRUD
```typescript
describe('Report Preferences', () => {
  test('creates report preference', async () => {
    const pref = await reportService.createPreference({
      userId: 'user-123',
      frequency: 'weekly',
      metrics: ['volume', 'progress', 'streak']
    });

    expect(pref.id).toBeDefined();
    expect(pref.userId).toBe('user-123');
    expect(pref.frequency).toBe('weekly');
  });

  test('updates report preference', async () => {
    const pref = await reportService.createPreference({
      userId: 'user-123',
      frequency: 'weekly'
    });

    const updated = await reportService.updatePreference(pref.id, {
      frequency: 'monthly'
    });

    expect(updated.frequency).toBe('monthly');
  });

  test('deletes report preference', async () => {
    const pref = await reportService.createPreference({
      userId: 'user-123',
      frequency: 'weekly'
    });

    await reportService.deletePreference(pref.id);

    const found = await reportService.getPreference(pref.id);
    expect(found).toBeNull();
  });
});
```

### BE-05: Report Generation Job Trigger
```typescript
describe('Report Generation', () => {
  test('triggers report generation job', async () => {
    const mockQueue = jest.fn();
    reportService.setQueue(mockQueue);

    await reportService.triggerReport({
      userId: 'user-123',
      reportType: 'weekly',
      startDate: '2026-02-04',
      endDate: '2026-02-11'
    });

    expect(mockQueue).toHaveBeenCalledWith(
      'generate-report',
      expect.objectContaining({
        userId: 'user-123',
        reportType: 'weekly'
      })
    );
  });
});
```

### BE-06: Auth Middleware
```typescript
describe('Auth Middleware', () => {
  test('accepts valid device ID', async () => {
    const req = mockRequest({
      headers: { 'x-device-id': 'valid-device-id-123' }
    });
    const res = mockResponse();
    const next = jest.fn();

    await authMiddleware(req, res, next);

    expect(next).toHaveBeenCalled();
    expect(req.deviceId).toBe('valid-device-id-123');
  });

  test('rejects missing header', async () => {
    const req = mockRequest({ headers: {} });
    const res = mockResponse();
    const next = jest.fn();

    await authMiddleware(req, res, next);

    expect(res.status).toHaveBeenCalledWith(401);
    expect(res.json).toHaveBeenCalledWith({
      error: 'Missing device ID'
    });
    expect(next).not.toHaveBeenCalled();
  });

  test('rejects malformed device ID', async () => {
    const req = mockRequest({
      headers: { 'x-device-id': 'invalid!' }
    });
    const res = mockResponse();
    const next = jest.fn();

    await authMiddleware(req, res, next);

    expect(res.status).toHaveBeenCalledWith(401);
    expect(res.json).toHaveBeenCalledWith({
      error: 'Invalid device ID format'
    });
  });
});
```

### BE-07: Rate Limiting
```typescript
describe('Rate Limiting', () => {
  test('allows requests under limit', async () => {
    const deviceId = 'device-123';

    for (let i = 0; i < 10; i++) {
      const req = mockRequest({
        headers: { 'x-device-id': deviceId }
      });
      const res = mockResponse();
      const next = jest.fn();

      await rateLimiter(req, res, next);

      expect(next).toHaveBeenCalled();
    }
  });

  test('allows requests at limit', async () => {
    const deviceId = 'device-456';
    const limit = 100; // per hour

    for (let i = 0; i < limit; i++) {
      const req = mockRequest({
        headers: { 'x-device-id': deviceId }
      });
      const res = mockResponse();
      const next = jest.fn();

      await rateLimiter(req, res, next);

      expect(next).toHaveBeenCalled();
    }
  });

  test('blocks requests over limit', async () => {
    const deviceId = 'device-789';
    const limit = 100;

    // Make limit + 1 requests
    for (let i = 0; i <= limit; i++) {
      const req = mockRequest({
        headers: { 'x-device-id': deviceId }
      });
      const res = mockResponse();
      const next = jest.fn();

      await rateLimiter(req, res, next);

      if (i < limit) {
        expect(next).toHaveBeenCalled();
      } else {
        expect(res.status).toHaveBeenCalledWith(429);
        expect(res.json).toHaveBeenCalledWith({
          error: 'Rate limit exceeded'
        });
        expect(next).not.toHaveBeenCalled();
      }
    }
  });
});
```

---

## 7. Backend Integration Tests

### BE-INT-01: Full Share Link Lifecycle
```typescript
describe('Share Link Integration', () => {
  test('complete share link lifecycle', async () => {
    const server = await startTestServer();

    // Create link
    const createRes = await request(server)
      .post('/api/share')
      .set('x-device-id', 'test-device')
      .send({
        workout: {
          name: 'Full Body A',
          exercises: [
            { name: 'Squat', sets: 4, reps: 8 },
            { name: 'Bench Press', sets: 3, reps: 10 }
          ]
        },
        expiresInHours: 24
      });

    expect(createRes.status).toBe(201);
    expect(createRes.body.shortCode).toBeDefined();

    const shortCode = createRes.body.shortCode;

    // Retrieve link
    const getRes = await request(server)
      .get(`/api/share/${shortCode}`);

    expect(getRes.status).toBe(200);
    expect(getRes.body.workout.name).toBe('Full Body A');
    expect(getRes.body.workout.exercises).toHaveLength(2);

    // Verify expiry
    // Fast-forward time by 25 hours
    jest.setSystemTime(Date.now() + 25 * 60 * 60 * 1000);

    const expiredRes = await request(server)
      .get(`/api/share/${shortCode}`);

    expect(expiredRes.status).toBe(404);
    expect(expiredRes.body.error).toBe('Link expired or not found');

    await server.close();
  });
});
```

### BE-INT-02: Report Preference → Job Trigger
```typescript
describe('Report Workflow Integration', () => {
  test('preference creation triggers report generation', async () => {
    const server = await startTestServer();
    const mockQueue = jest.fn();

    // Create preference
    const prefRes = await request(server)
      .post('/api/reports/preferences')
      .set('x-device-id', 'test-device')
      .send({
        frequency: 'weekly',
        metrics: ['volume', 'progress']
      });

    expect(prefRes.status).toBe(201);

    // Manually trigger report
    const triggerRes = await request(server)
      .post('/api/reports/generate')
      .set('x-device-id', 'test-device')
      .send({
        reportType: 'weekly'
      });

    expect(triggerRes.status).toBe(202);
    expect(triggerRes.body.jobId).toBeDefined();

    // Verify job queued
    // (In real implementation, check queue directly)

    await server.close();
  });
});
```

### BE-INT-03: Database Connection and Queries
```typescript
describe('Database Integration', () => {
  test('executes Prisma queries successfully', async () => {
    const prisma = new PrismaClient();

    // Create
    const share = await prisma.shareLink.create({
      data: {
        shortCode: 'TEST1234',
        workout: {
          name: 'Test',
          exercises: []
        },
        expiresAt: new Date(Date.now() + 24 * 60 * 60 * 1000)
      }
    });

    expect(share.id).toBeDefined();

    // Read
    const found = await prisma.shareLink.findUnique({
      where: { shortCode: 'TEST1234' }
    });

    expect(found).toBeDefined();
    expect(found.shortCode).toBe('TEST1234');

    // Delete
    await prisma.shareLink.delete({
      where: { id: share.id }
    });

    const deleted = await prisma.shareLink.findUnique({
      where: { id: share.id }
    });

    expect(deleted).toBeNull();

    await prisma.$disconnect();
  });
});
```

### BE-INT-04: Health Endpoint
```typescript
describe('Health Check Integration', () => {
  test('returns correct health status', async () => {
    const server = await startTestServer();

    const res = await request(server)
      .get('/api/health');

    expect(res.status).toBe(200);
    expect(res.body).toMatchObject({
      status: 'healthy',
      version: expect.stringMatching(/\d+\.\d+\.\d+/),
      timestamp: expect.any(String)
    });

    await server.close();
  });
});
```

---

## 8. Requirement-to-Test Matrix

| Requirement | Unit Test | Integration Test | UI Test |
|-------------|-----------|------------------|---------|
| Workout generation respects equipment | WG-04 | INT-02 | — |
| Workout duration matches target ±5 min | WG-02 | INT-02 | — |
| Training split adherence (PPL, UL, FB) | WG-03 | INT-02 | — |
| Recovery state influences exercise selection | WG-05 | — | — |
| User can exclude specific exercises | WG-06 | — | — |
| Injury filters exclude unsafe exercises | WG-07 | — | — |
| Pregnancy mode adjusts exercise selection | WG-07 | — | — |
| Circuit/superset grouping when enabled | WG-08 | — | UI-01 |
| Freshness decays over 72 hours | RM-01 | — | — |
| Workout stimulus reduces freshness | RM-02 | INT-02 | — |
| Manual freshness adjustments persist | RM-03 | — | — |
| Plate calculator handles standard/kg/limited | PC-01-03 | — | UI-02 |
| Streak calculation respects weekly boundaries | ST-03 | — | — |
| Milestones trigger at correct counts | ST-05 | — | — |
| Rest timer countdown accurate to ±1s | TM-01 | — | — |
| Pause state persists across app restart | TM-02 | — | UI-03 |
| Auto-finish after 3h paused | TM-03 | — | — |
| RiR prompt on last set of exercise | TM-04 | INT-02 | Happy Path |
| Onboarding saves plan preferences | — | INT-01 | Happy Path |
| HealthKit export includes workout data | — | INT-03 | — |
| Free users cannot access premium features | — | INT-04 | — |
| Deep links navigate to correct screen | — | INT-05 | — |
| Share link creation and retrieval | BE-01, BE-03 | BE-INT-01 | — |
| Share link expiry enforced | BE-03 | BE-INT-01 | — |
| Report preferences CRUD operations | BE-04 | BE-INT-02 | — |
| Auth middleware validates device ID | BE-06 | — | — |
| Rate limiting enforced at 100 req/hour | BE-07 | — | — |
| App launch time < 2s | PERF-01 | — | — |
| Workout generation < 500ms | PERF-02 | — | — |
| Scroll maintains 60fps | PERF-03 | — | — |
| No memory leaks during workout session | PERF-04 | — | — |
| VoiceOver navigation accessible | — | — | UI-04 |
| Dynamic Type support (largest size) | — | — | UI-05 |

---

## 9. Regression Suite

### Smoke Test Subset (10 tests - 5 minutes)
Run on every commit to main:

1. **WG-02**: Duration scaling (45 min only)
2. **WG-04**: Equipment filtering (full gym only)
3. **RM-01**: Freshness decay (24h check only)
4. **PC-01**: Standard plate calculation (225 lb)
5. **TM-01**: Rest timer countdown (30s test)
6. **BE-01**: Share link creation (valid payload)
7. **BE-06**: Auth middleware (valid device ID)
8. **INT-02**: Workout generation → log flow
9. **Happy Path**: First 3 steps only (onboarding → start workout → log 1 set)
10. **BE-INT-04**: Health endpoint

**Pass Criteria**: All 10 tests pass in < 5 minutes

### Full Regression Suite (Pre-Release)
Run before each App Store submission and weekly on develop branch:

- All unit tests (iOS + Backend): ~200 tests
- All integration tests: ~10 tests
- All UI tests: ~6 tests
- Performance baseline validation

**Pass Criteria**:
- 100% of unit tests pass
- 100% of integration tests pass
- 95% of UI tests pass (allow 1 flaky test retry)
- Performance metrics within 10% of baseline

### Performance Regression Thresholds

| Metric | Baseline | Warning Threshold | Failure Threshold |
|--------|----------|-------------------|-------------------|
| App Launch Time | 1.2s | 1.8s | 2.0s |
| Workout Generation | 200ms | 400ms | 500ms |
| Scroll FPS | 60 fps | 55 fps | 50 fps |
| Memory Usage (active workout) | 80 MB | 120 MB | 150 MB |

---

## 10. App Store Submission Checklist

### Pre-Submission Testing
- [ ] All unit tests pass (iOS + Backend)
- [ ] All integration tests pass
- [ ] All UI tests pass (including accessibility)
- [ ] Performance tests within thresholds
- [ ] No crashes in 1-hour stress test (continuous workout logging)
- [ ] No memory leaks detected in Instruments
- [ ] Test on physical devices (iPhone 15, iPhone 15 Pro Max)
- [ ] Test on oldest supported iOS version (iOS 17.0)

### App Store Requirements
- [ ] HealthKit usage descriptions accurate in Info.plist
  - "IronForge writes workout data to HealthKit to track your fitness progress"
  - "IronForge reads HealthKit data to avoid duplicate workout entries"
- [ ] Subscription terms displayed correctly on paywall
- [ ] Restore purchases button functional
- [ ] Privacy nutrition labels accurate
  - Data collected: Workout data, device ID
  - Data linked to user: Workout history (if signed in)
  - Data not linked: Anonymous analytics
- [ ] App Review notes prepared:
  - Test account credentials (if applicable)
  - Subscription testing notes
  - HealthKit demo instructions

### Screenshots & Metadata
- [ ] Screenshots prepared for all required device sizes:
  - 6.7" (iPhone 15 Pro Max)
  - 6.1" (iPhone 15 Pro)
  - 5.5" (iPhone 8 Plus) - if supporting iOS 16
- [ ] App preview video (optional but recommended)
- [ ] App description highlights key features
- [ ] Keywords optimized for ASO
- [ ] Privacy policy URL valid and accessible

### Post-Submission Monitoring
- [ ] App Review status monitored daily
- [ ] Crash reporting dashboard reviewed
- [ ] First 24h user feedback monitored
- [ ] Analytics events validated in production

---

## 11. Observability Checklist

### iOS Crash Reporting
- [ ] Crash reporting SDK integrated (Firebase Crashlytics or Sentry)
- [ ] dSYM files automatically uploaded to crash reporting service
- [ ] Critical user flows tagged with breadcrumbs:
  - Onboarding completion
  - Workout start
  - Workout completion
  - Subscription purchase
- [ ] Alert configured for crash-free user rate < 99%

### iOS Analytics
- [ ] Analytics events firing correctly:
  - `onboarding_completed`
  - `workout_generated`
  - `workout_started`
  - `workout_completed`
  - `exercise_logged`
  - `share_link_created`
  - `subscription_started`
  - `subscription_cancelled`
- [ ] Event parameters include:
  - User experience level
  - Training split
  - Equipment profile
  - Workout duration
- [ ] Privacy-compliant: No PII in event data

### Backend Logging
- [ ] Structured logging (JSON format) configured
- [ ] Log levels appropriate:
  - INFO: API requests, job triggers
  - WARN: Rate limit hits, validation failures
  - ERROR: Uncaught exceptions, database errors
- [ ] Request correlation IDs included
- [ ] Sensitive data redacted from logs (device IDs truncated)

### Backend Error Alerting
- [ ] Error alerting configured for:
  - HTTP 5xx responses > 1% of requests
  - Database connection failures
  - Queue processing failures
  - Share link resolution errors
- [ ] On-call rotation defined
- [ ] Runbook documented for common issues

### API Response Time Monitoring
- [ ] APM tool integrated (DataDog, New Relic, or similar)
- [ ] Response time percentiles tracked:
  - P50 < 100ms
  - P95 < 500ms
  - P99 < 1000ms
- [ ] Alerts for:
  - P95 response time > 1000ms for 5 minutes
  - Error rate > 5% for 2 minutes
- [ ] Database query performance monitored
- [ ] Slow query log enabled (queries > 1s)

### Synthetic Monitoring
- [ ] Health endpoint checked every 1 minute from external monitor
- [ ] Share link creation tested every 5 minutes (synthetic transaction)
- [ ] Alert on 3 consecutive health check failures

---

## Test Execution Schedule

| Frequency | Test Suite | Duration | Trigger |
|-----------|------------|----------|---------|
| On every PR | Smoke tests | 5 min | Automated (CI) |
| Daily | Full unit tests (iOS) | 15 min | Automated (CI, 2am) |
| Daily | Backend tests | 3 min | Automated (CI, 2am) |
| Weekly | Full regression + UI tests | 45 min | Automated (CI, Sunday 2am) |
| Pre-release | Full suite + performance + manual QA | 2 hours | Manual trigger |
| Post-release | Production smoke tests | 10 min | Manual (within 1h of release) |

---

## Test Data Management

### Seed Data
- Sample workouts for each split type (10 workouts)
- Sample user profiles (beginner, intermediate, advanced)
- Sample workout history (10, 50, 100, 500 sessions)
- Sample equipment profiles (none, home, full gym)

### Test Fixtures
- Exercise database subset (50 exercises covering all muscle groups)
- Plate calculator test cases (20 weight scenarios)
- Recovery state snapshots (fresh, moderate, fatigued)

### Data Cleanup
- Reset SwiftData container after each UI test
- Clear backend test database after each integration test suite
- Purge expired share links daily in production (automated job)

---

## Continuous Improvement

### Test Metrics Dashboard
Track and review quarterly:
- Test coverage % (target: 80% unit, 60% overall)
- Test execution time trend
- Flaky test rate (target: < 2%)
- Bug escape rate (bugs found in production vs testing)
- Mean time to detect (MTTD) for critical bugs

### Quarterly Test Review
- Identify redundant tests for removal
- Add tests for top 3 production bugs
- Update performance baselines
- Review and update test documentation

---

**Document Status**: ✅ Complete
**Next Review Date**: 2026-05-11
**Owner**: Engineering Team
