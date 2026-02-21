import Foundation

struct RecoveryCalculator: RecoveryCalculating {
    /// Conversion factor from lbs to kg for volume normalization.
    static let lbToKg: Double = 0.453592

    func freshness(for muscleGroup: MuscleGroup, state: RecoveryState, at date: Date) -> Double {
        // Recovery model:
        // - Base recovery time: 48 hours for full recovery
        // - Higher volume = slower recovery (up to 72 hours)
        // - Freshness increases linearly over time since last stimulus
        // - Clamp to 0-100
        // - Apply manual adjustment
        //
        // NOTE: All volume thresholds below are calibrated in kg-reps.
        // Callers must normalize volume to kg-reps before storing in
        // lastStimulusVolume (e.g. multiply lb-reps by lbToKg).

        guard let lastStimulus = state.lastStimulusDate else {
            // No workout recorded, fully recovered
            return min(max(100 + state.manualAdjustment, 0), 100)
        }

        let hoursSinceStimulus = date.timeIntervalSince(lastStimulus) / 3600
        let baseRecoveryHours: Double = 48

        // Volume factor: higher volume means slower recovery
        // Thresholds are in kg-reps:
        // Light volume (<3000 kg-reps): 1.0x recovery speed
        // Moderate volume (3000-6000 kg-reps): 1.25x recovery time
        // Heavy volume (>6000 kg-reps): 1.5x recovery time
        let volumeFactor: Double
        if state.lastStimulusVolume < 3000 {
            volumeFactor = 1.0
        } else if state.lastStimulusVolume < 6000 {
            volumeFactor = 1.25
        } else {
            volumeFactor = 1.5
        }

        let adjustedRecoveryHours = baseRecoveryHours * volumeFactor

        // Linear recovery progression: 0% at stimulus, 100% at full recovery time
        let recoveryProgress = min(hoursSinceStimulus / adjustedRecoveryHours, 1.0)

        // Calculate base freshness from recovery progress
        // Start from the fatigue level and recover linearly to 100
        let initialFatigue: Double
        if state.lastStimulusVolume < 3000 {
            initialFatigue = 40 // Light workout
        } else if state.lastStimulusVolume < 6000 {
            initialFatigue = 25 // Moderate workout
        } else {
            initialFatigue = 10 // Heavy workout
        }

        let baseFreshness = initialFatigue + (100 - initialFatigue) * recoveryProgress

        // Apply manual adjustment and clamp to 0-100
        let finalFreshness = baseFreshness + state.manualAdjustment
        return min(max(finalFreshness, 0), 100)
    }

    /// Apply a training stimulus to a muscle group's recovery state.
    ///
    /// - Parameter volume: Total session volume **in kg-reps**. Callers using lb-reps
    ///   must convert first: `volumeLb * RecoveryCalculator.lbToKg`.
    func applyStimulus(to state: RecoveryState, volume: Double, at date: Date) -> RecoveryState {
        // Set freshness based on volume intensity (thresholds in kg-reps)
        // Light (<3000 kg-reps): freshness drops to 40
        // Moderate (3000-6000 kg-reps): freshness drops to 25
        // Heavy (>6000 kg-reps): freshness drops to 10

        let newFreshness: Double
        if volume < 3000 {
            newFreshness = 40
        } else if volume < 6000 {
            newFreshness = 25
        } else {
            newFreshness = 10
        }

        // Update state
        state.freshness = newFreshness
        state.lastStimulusDate = date
        state.lastStimulusVolume = volume
        state.updatedAt = date

        return state
    }
}
