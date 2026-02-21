import Foundation
import SwiftData

@Model
final class RecoveryState {
    @Attribute(.unique) var muscleGroup: String // MuscleGroup.rawValue
    var freshness: Double // 0-100, 100 = fully recovered
    var lastStimulusDate: Date?
    var lastStimulusVolume: Double // total volume in last session
    var manualAdjustment: Double // user override offset
    var updatedAt: Date

    init(muscleGroup: MuscleGroup, freshness: Double = 100, lastStimulusDate: Date? = nil, lastStimulusVolume: Double = 0, manualAdjustment: Double = 0) {
        self.muscleGroup = muscleGroup.rawValue
        self.freshness = freshness
        self.lastStimulusDate = lastStimulusDate
        self.lastStimulusVolume = lastStimulusVolume
        self.manualAdjustment = manualAdjustment
        self.updatedAt = Date()
    }

    var muscleGroupEnum: MuscleGroup? {
        MuscleGroup(rawValue: muscleGroup)
    }

    nonisolated func calculatedFreshness(at date: Date = Date()) -> Double {
        guard let lastStimulus = lastStimulusDate else { return 100 }
        let hoursSince = date.timeIntervalSince(lastStimulus) / 3600
        let baseRecoveryHours: Double = 48
        let volumeFactor = min(lastStimulusVolume / 5000, 2.0) // higher volume = slower recovery
        let adjustedRecoveryHours = baseRecoveryHours * (1 + volumeFactor * 0.5)
        let recoveryProgress = min(hoursSince / adjustedRecoveryHours, 1.0)
        let baseFreshness = recoveryProgress * 100
        return min(max(baseFreshness + manualAdjustment, 0), 100)
    }
}
