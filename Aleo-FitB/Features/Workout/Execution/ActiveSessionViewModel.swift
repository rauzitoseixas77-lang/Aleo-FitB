import Foundation
import SwiftData
import Observation
import UserNotifications

@MainActor
@Observable
final class ActiveSessionViewModel {
    private let container: AppContainer
    private let modelContext: ModelContext

    // Session State
    var session: WorkoutSession
    var currentExerciseIndex = 0
    var currentSetIndex = 0
    var isPaused = false
    var isShowingRirPrompt = false
    var selectedRir: Int?
    var persistenceErrorMessage: String?

    // Elapsed Timer
    var elapsedSeconds: Int = 0
    private nonisolated(unsafe) var elapsedTimer: Timer?

    // Rest Timer
    var isRestTimerActive = false
    var restTimeRemaining: Int = 0
    private nonisolated(unsafe) var restTimer: Timer?

    // Input State
    var currentWeight: String = ""
    var currentReps: String = ""
    var exerciseNotes: String = ""

    // Auto-finish tracking
    private var pausedAt: Date?
    private nonisolated(unsafe) var autoFinishTimer: Timer?

    // Computed
    var currentExercise: ExerciseLog? {
        guard currentExerciseIndex < session.exerciseLogs.count else { return nil }
        return session.exerciseLogs[currentExerciseIndex]
    }

    var currentSet: SetLog? {
        guard let exercise = currentExercise,
              currentSetIndex < exercise.sets.count else { return nil }
        return exercise.sets[currentSetIndex]
    }

    var progress: Double {
        let totalSets = session.exerciseLogs.reduce(0) { $0 + $1.sets.count }
        let completedSets = session.exerciseLogs.reduce(0) { sum, exercise in
            sum + exercise.sets.filter { $0.isCompleted }.count
        }
        guard totalSets > 0 else { return 0 }
        return Double(completedSets) / Double(totalSets)
    }

    var isLastSetOfExercise: Bool {
        guard let exercise = currentExercise else { return false }
        return currentSetIndex == exercise.sets.count - 1
    }

    var canGoToNextSet: Bool {
        currentSet?.isCompleted ?? false
    }

    var canGoToPreviousSet: Bool {
        !(currentExerciseIndex == 0 && currentSetIndex == 0)
    }

    init(draft: WorkoutDraft, container: AppContainer) {
        self.container = container
        self.modelContext = ModelContext(container.modelContainer)

        // Create session from draft
        let session = WorkoutSession(
            name: draft.name,
            targetDurationMinutes: draft.estimatedDurationMinutes,
            targetMuscles: draft.targetMuscles
        )
        session.status = .active
        session.startedAt = Date()

        // Convert draft exercises to exercise logs
        for (index, draftExercise) in draft.exercises.enumerated() {
            let exerciseLog = ExerciseLog(
                exerciseId: draftExercise.exerciseId,
                exerciseName: draftExercise.exerciseName,
                orderIndex: index,
                targetMuscles: draftExercise.primaryMuscles,
                notes: draftExercise.notes,
                supersetGroupId: draftExercise.supersetGroupId
            )

            // Convert draft sets to set logs
            for (setIndex, draftSet) in draftExercise.sets.enumerated() {
                let setLog = SetLog(
                    orderIndex: setIndex,
                    type: draftSet.type,
                    targetReps: draftSet.targetReps,
                    weight: draftSet.weight,
                    weightUnit: draftSet.weightUnit,
                    restSeconds: draftExercise.restSeconds
                )
                exerciseLog.sets.append(setLog)
            }

            session.exerciseLogs.append(exerciseLog)
        }

        self.session = session
        modelContext.insert(session)

        // Initialize current set inputs
        prefillCurrentSetInputs()

        // Start elapsed timer
        startElapsedTimer()
    }

    // MARK: - Elapsed Timer

    var formattedElapsedTime: String {
        let hours = elapsedSeconds / 3600
        let minutes = (elapsedSeconds % 3600) / 60
        let seconds = elapsedSeconds % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%d:%02d", minutes, seconds)
    }

    var formattedTargetTime: String? {
        let target = session.targetDurationMinutes
        guard target > 0 else { return nil }
        let hours = target / 60
        let minutes = target % 60
        if hours > 0 {
            return String(format: "%d:%02d:00", hours, minutes)
        }
        return String(format: "%d:00", minutes)
    }

    private func startElapsedTimer() {
        elapsedTimer?.invalidate()
        elapsedTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
            guard let self else {
                timer.invalidate()
                return
            }
            MainActor.assumeIsolated {
                self.elapsedSeconds += 1
            }
        }
    }

    private func stopElapsedTimer() {
        elapsedTimer?.invalidate()
        elapsedTimer = nil
    }

    // MARK: - Set Completion

    func completeCurrentSet() {
        guard let set = currentSet else { return }

        set.completedReps = Int(currentReps) ?? set.targetReps
        set.weight = Double(currentWeight) ?? set.weight
        set.isCompleted = true
        set.completedAt = Date()

        saveContext(errorPrefix: "Failed to save set progress")

        // Start rest timer if not last set
        if !isLastSetOfExercise {
            startRestTimer(duration: set.restSeconds ?? 90)
        } else {
            // Show RiR prompt
            isShowingRirPrompt = true
        }

        // Auto-advance if not showing RiR prompt
        if !isShowingRirPrompt {
            Task {
                try? await Task.sleep(for: .milliseconds(500))
                advanceToNextSet()
            }
        }
    }

    func submitRir() {
        guard let set = currentSet else { return }
        set.rir = selectedRir

        saveContext(errorPrefix: "Failed to save RiR entry")

        isShowingRirPrompt = false
        selectedRir = nil

        advanceToNextSet()
    }

    func skipRir() {
        isShowingRirPrompt = false
        selectedRir = nil
        advanceToNextSet()
    }

    // MARK: - Navigation

    func advanceToNextSet() {
        guard let exercise = currentExercise else { return }

        if currentSetIndex < exercise.sets.count - 1 {
            // Move to next set in current exercise
            currentSetIndex += 1
            prefillCurrentSetInputs()
        } else {
            // Move to next exercise
            if currentExerciseIndex < session.exerciseLogs.count - 1 {
                currentExerciseIndex += 1
                currentSetIndex = 0
                prefillCurrentSetInputs()
            } else {
                // Workout complete
                finishWorkout()
            }
        }
    }

    func goToPreviousSet() {
        if currentSetIndex > 0 {
            currentSetIndex -= 1
        } else if currentExerciseIndex > 0 {
            currentExerciseIndex -= 1
            if let exercise = currentExercise {
                currentSetIndex = exercise.sets.count - 1
            }
        }
        prefillCurrentSetInputs()
    }

    private func prefillCurrentSetInputs() {
        guard let set = currentSet else { return }

        // Prefill with target or completed values
        if let weight = set.weight {
            currentWeight = String(format: "%.1f", weight)
        } else {
            currentWeight = ""
        }

        if let reps = set.completedReps ?? set.targetReps {
            currentReps = "\(reps)"
        } else {
            currentReps = ""
        }
    }

    // MARK: - Mid-Session Exercise Management

    func addExerciseDuringSession(_ exercise: Exercise) {
        let nextIndex = session.exerciseLogs.count

        // Look up progress snapshot for weight suggestion
        let snapshotDescriptor = FetchDescriptor<ExerciseProgressSnapshot>()
        let snapshots = (try? modelContext.fetch(snapshotDescriptor)) ?? []
        let snapshot = snapshots.first(where: { $0.exerciseId == exercise.id })

        let suggestedWeight = snapshot?.lastWeight

        let exerciseLog = ExerciseLog(
            exerciseId: exercise.id,
            exerciseName: exercise.name,
            orderIndex: nextIndex,
            targetMuscles: exercise.primaryMuscles,
            notes: exercise.instructions,
            supersetGroupId: nil
        )

        // Add 3 default sets
        let weightUnit: String = {
            let prefsDescriptor = FetchDescriptor<UserPreferences>()
            return (try? modelContext.fetch(prefsDescriptor).first)?.weightUnit.rawValue ?? "lb"
        }()

        for i in 0..<3 {
            let setLog = SetLog(
                orderIndex: i,
                type: .normal,
                targetReps: 10,
                weight: suggestedWeight,
                weightUnit: weightUnit,
                restSeconds: 90
            )
            exerciseLog.sets.append(setLog)
        }

        session.exerciseLogs.append(exerciseLog)

        // Add new muscles to target list
        let existingMuscles = Set(session.targetMuscles)
        let newMuscles = exercise.primaryMuscles.filter { !existingMuscles.contains($0) }
        if !newMuscles.isEmpty {
            session.targetMuscles.append(contentsOf: newMuscles)
        }

        saveContext(errorPrefix: "Failed to add exercise to session")
    }

    func removeExerciseDuringSession(at index: Int) {
        guard index >= 0, index < session.exerciseLogs.count else { return }
        guard session.exerciseLogs.count > 1 else { return } // Don't remove the only exercise

        session.exerciseLogs.remove(at: index)

        // Adjust current position if needed
        if currentExerciseIndex >= session.exerciseLogs.count {
            currentExerciseIndex = session.exerciseLogs.count - 1
            currentSetIndex = 0
            prefillCurrentSetInputs()
        } else if index == currentExerciseIndex {
            currentSetIndex = 0
            prefillCurrentSetInputs()
        } else if index < currentExerciseIndex {
            currentExerciseIndex -= 1
        }

        saveContext(errorPrefix: "Failed to remove exercise from session")
    }

    // MARK: - Rest Timer

    func startRestTimer(duration: Int) {
        restTimeRemaining = duration
        isRestTimerActive = true

        // Schedule background notification for when rest completes
        scheduleRestCompleteNotification(in: duration)

        restTimer?.invalidate()
        restTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
            guard let self else {
                timer.invalidate()
                return
            }
            MainActor.assumeIsolated {
                if self.restTimeRemaining > 0 {
                    self.restTimeRemaining -= 1
                } else {
                    self.onRestTimerComplete()
                }
            }
        }
    }

    private func onRestTimerComplete() {
        // Play sound and/or haptic based on user preferences
        let prefsDescriptor = FetchDescriptor<UserPreferences>()
        let preferences = try? modelContext.fetch(prefsDescriptor).first

        if preferences?.restTimerSound ?? true {
            SoundManager.playCompletionSound()
        }
        if preferences?.restTimerVibration ?? true {
            SoundManager.playHapticFeedback()
        }

        // Cancel the background notification since we handled it in-app
        cancelRestCompleteNotification()

        stopRestTimer()
    }

    func stopRestTimer() {
        restTimer?.invalidate()
        restTimer = nil
        isRestTimerActive = false
        restTimeRemaining = 0
    }

    func addRestTime(seconds: Int) {
        restTimeRemaining += seconds
        // Reschedule the background notification with updated time
        cancelRestCompleteNotification()
        if restTimeRemaining > 0 {
            scheduleRestCompleteNotification(in: restTimeRemaining)
        }
    }

    func skipRest() {
        cancelRestCompleteNotification()
        stopRestTimer()
    }

    // MARK: - Background Notifications

    private static let restNotificationId = "ironforge.rest.complete"

    private func scheduleRestCompleteNotification(in seconds: Int) {
        let center = UNUserNotificationCenter.current()

        // Request permission if needed (first time only)
        center.requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }

        let content = UNMutableNotificationContent()
        content.title = "Rest Complete"
        content.body = "Time for your next set! 💪"
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(max(1, seconds)), repeats: false)
        let request = UNNotificationRequest(identifier: Self.restNotificationId, content: content, trigger: trigger)
        center.add(request)
    }

    private func cancelRestCompleteNotification() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [Self.restNotificationId])
    }

    // MARK: - Pause / Resume

    func pauseWorkout() {
        isPaused = true
        pausedAt = Date()
        session.status = .paused
        session.pausedAt = Date()
        saveContext(errorPrefix: "Failed to pause workout")

        stopRestTimer()
        stopElapsedTimer()
        startAutoFinishTimer()
    }

    func resumeWorkout() {
        isPaused = false
        session.status = .active
        saveContext(errorPrefix: "Failed to resume workout")

        startElapsedTimer()
        cancelAutoFinishTimer()
    }

    private func startAutoFinishTimer() {
        // Auto-finish after 3 hours of pause
        cancelAutoFinishTimer()
        autoFinishTimer = Timer.scheduledTimer(withTimeInterval: 10800, repeats: false) { [weak self] timer in
            guard let self else {
                timer.invalidate()
                return
            }
            MainActor.assumeIsolated {
                self.finishWorkout()
            }
        }
    }

    private func cancelAutoFinishTimer() {
        autoFinishTimer?.invalidate()
        autoFinishTimer = nil
    }

    // MARK: - Finish Workout

    func finishWorkout() {
        session.status = .completed
        session.completedAt = Date()

        // Calculate duration
        if let startedAt = session.startedAt {
            session.totalDurationSeconds = Int(Date().timeIntervalSince(startedAt))
        }

        // Calculate total volume and determine volume unit from the session's sets
        var totalVolume = 0.0
        var detectedUnit = "lb"
        for exerciseLog in session.exerciseLogs {
            for set in exerciseLog.sets where set.isCompleted {
                let weight = set.weight ?? 0
                let reps = set.completedReps ?? 0
                totalVolume += weight * Double(reps)
                if weight > 0 {
                    detectedUnit = set.weightUnit
                }
            }
        }
        session.totalVolume = totalVolume
        session.volumeUnit = detectedUnit

        // Estimate calories using METs formula: calories = MET * bodyWeightKg * durationHours
        // MET value of 6.0 for strength training (standard value)
        let durationHours = Double(session.totalDurationSeconds) / 3600.0
        let strengthTrainingMET = 6.0
        let bodyWeightKg: Double = {
            let prefsDescriptor = FetchDescriptor<UserPreferences>()
            let preferences = try? modelContext.fetch(prefsDescriptor).first
            return preferences?.bodyWeightKg ?? 70.0 // default 70kg if not set
        }()
        session.estimatedCalories = strengthTrainingMET * bodyWeightKg * durationHours

        updateExerciseProgressSnapshots()

        saveContext(errorPrefix: "Failed to finish workout")

        // Sync to Apple Health if enabled
        syncToHealthKit()

        stopRestTimer()
        stopElapsedTimer()
        cancelAutoFinishTimer()
    }

    private func syncToHealthKit() {
        let prefsDescriptor = FetchDescriptor<UserPreferences>()
        guard let preferences = try? modelContext.fetch(prefsDescriptor).first,
              preferences.healthKitEnabled,
              let startedAt = session.startedAt,
              let completedAt = session.completedAt else {
            return
        }

        let healthData = WorkoutHealthData(
            id: session.id,
            name: session.name,
            startedAt: startedAt,
            completedAt: completedAt,
            estimatedCalories: session.estimatedCalories
        )

        Task {
            do {
                try await container.healthKitManager.writeWorkout(data: healthData)
            } catch {
                // Don't block workout completion — HealthKit sync is best-effort
                persistenceErrorMessage = "Workout saved, but HealthKit sync failed: \(error.localizedDescription)"
            }
        }
    }

    func updateTargetDuration(minutes: Int) {
        session.targetDurationMinutes = min(max(minutes, 15), 180)
        saveContext(errorPrefix: "Failed to update target duration")
    }

    func updateCompletedDuration(minutes: Int) {
        session.totalDurationSeconds = max(0, minutes * 60)
        // Recalculate calories using METs formula
        let durationHours = Double(minutes) / 60.0
        let strengthTrainingMET = 6.0
        let bodyWeightKg: Double = {
            let prefsDescriptor = FetchDescriptor<UserPreferences>()
            let preferences = try? modelContext.fetch(prefsDescriptor).first
            return preferences?.bodyWeightKg ?? 70.0
        }()
        session.estimatedCalories = strengthTrainingMET * bodyWeightKg * durationHours
        saveContext(errorPrefix: "Failed to update completed duration")
    }

    private func updateExerciseProgressSnapshots() {
        let descriptor = FetchDescriptor<ExerciseProgressSnapshot>()
        let existingSnapshots = (try? modelContext.fetch(descriptor)) ?? []
        var snapshotByExerciseId: [String: ExerciseProgressSnapshot] = [:]
        for snapshot in existingSnapshots {
            snapshotByExerciseId[snapshot.exerciseId] = snapshot
        }

        for exerciseLog in session.exerciseLogs {
            let completedSets = exerciseLog.sets.filter { $0.isCompleted }
            guard !completedSets.isEmpty else { continue }

            var sessionVolume = 0.0
            var sessionMaxWeight = 0.0
            var sessionMaxE1RM = 0.0
            var lastWeight = 0.0
            var weightUnit = "lb"

            for set in completedSets {
                let weight = set.weight ?? 0
                let reps = Double(set.completedReps ?? 0)
                if weight > 0 {
                    lastWeight = weight
                    weightUnit = set.weightUnit
                }
                sessionVolume += weight * reps
                sessionMaxWeight = max(sessionMaxWeight, weight)
                if reps > 0 {
                    sessionMaxE1RM = max(sessionMaxE1RM, estimateOneRepMax(weight: weight, reps: reps))
                }
            }

            let snapshot = snapshotByExerciseId[exerciseLog.exerciseId] ?? {
                let created = ExerciseProgressSnapshot(
                    exerciseId: exerciseLog.exerciseId,
                    exerciseName: exerciseLog.exerciseName
                )
                modelContext.insert(created)
                snapshotByExerciseId[exerciseLog.exerciseId] = created
                return created
            }()

            snapshot.exerciseName = exerciseLog.exerciseName
            snapshot.weightUnit = weightUnit
            snapshot.lastWeight = lastWeight
            snapshot.maxWeight = max(snapshot.maxWeight, sessionMaxWeight)
            snapshot.estimatedOneRepMax = max(snapshot.estimatedOneRepMax, sessionMaxE1RM)
            snapshot.previousSessionVolume = snapshot.lastSessionVolume
            snapshot.lastSessionVolume = sessionVolume
            snapshot.lastPerformedAt = session.completedAt
            snapshot.updatedAt = Date()
            snapshot.sessionCount += 1

            if snapshot.previousSessionVolume > 0 {
                snapshot.volumeTrendPercent = ((sessionVolume - snapshot.previousSessionVolume) / snapshot.previousSessionVolume) * 100
            } else {
                snapshot.volumeTrendPercent = 0
            }

            // Calculate average RIR for this session's exercise
            let setsWithRir = completedSets.compactMap { $0.rir }
            if !setsWithRir.isEmpty {
                let sessionAverageRir = Double(setsWithRir.reduce(0, +)) / Double(setsWithRir.count)
                let previousRir = snapshot.lastAverageRir
                snapshot.rirTrend = previousRir.map { sessionAverageRir - $0 }
                snapshot.lastAverageRir = sessionAverageRir
            }
        }
    }

    private func estimateOneRepMax(weight: Double, reps: Double) -> Double {
        // Epley formula
        weight * (1 + (reps / 30))
    }

    func cancelWorkout() {
        session.status = .cancelled
        saveContext(errorPrefix: "Failed to cancel workout")

        stopRestTimer()
        stopElapsedTimer()
        cancelAutoFinishTimer()
    }

    func clearPersistenceError() {
        persistenceErrorMessage = nil
    }

    private func saveContext(errorPrefix: String) {
        do {
            try modelContext.save()
        } catch {
            persistenceErrorMessage = "\(errorPrefix): \(error.localizedDescription)"
        }
    }

    deinit {
        restTimer?.invalidate()
        elapsedTimer?.invalidate()
        autoFinishTimer?.invalidate()
    }
}
