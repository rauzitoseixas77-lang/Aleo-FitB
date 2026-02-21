import Foundation
import SwiftData

@Model
final class ExerciseProgressSnapshot {
    @Attribute(.unique) var exerciseId: String
    var exerciseName: String
    var weightUnit: String
    var lastWeight: Double
    var maxWeight: Double
    var estimatedOneRepMax: Double
    var lastSessionVolume: Double
    var previousSessionVolume: Double
    var volumeTrendPercent: Double
    var lastAverageRir: Double?
    var rirTrend: Double?
    var sessionCount: Int
    var lastPerformedAt: Date?
    var updatedAt: Date

    init(
        exerciseId: String,
        exerciseName: String,
        weightUnit: String = "lb",
        lastWeight: Double = 0,
        maxWeight: Double = 0,
        estimatedOneRepMax: Double = 0,
        lastSessionVolume: Double = 0,
        previousSessionVolume: Double = 0,
        volumeTrendPercent: Double = 0,
        lastPerformedAt: Date? = nil
    ) {
        self.exerciseId = exerciseId
        self.exerciseName = exerciseName
        self.weightUnit = weightUnit
        self.lastWeight = lastWeight
        self.maxWeight = maxWeight
        self.estimatedOneRepMax = estimatedOneRepMax
        self.lastSessionVolume = lastSessionVolume
        self.previousSessionVolume = previousSessionVolume
        self.volumeTrendPercent = volumeTrendPercent
        self.lastAverageRir = nil
        self.rirTrend = nil
        self.sessionCount = 0
        self.lastPerformedAt = lastPerformedAt
        self.updatedAt = Date()
    }
}
