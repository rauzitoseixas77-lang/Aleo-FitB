import Foundation
import SwiftData

enum WorkoutStatus: String, Codable {
    case draft, active, paused, completed, cancelled
}

@Model
final class WorkoutSession {
    @Attribute(.unique) var id: String
    var name: String
    var status: WorkoutStatus
    var startedAt: Date?
    var completedAt: Date?
    var pausedAt: Date?
    var totalDurationSeconds: Int
    var targetDurationMinutes: Int
    var targetMuscles: [MuscleGroup]
    @Relationship(deleteRule: .cascade) var exerciseLogs: [ExerciseLog]
    var notes: String
    var estimatedCalories: Double
    var totalVolume: Double
    var volumeUnit: String // "lb" or "kg"
    var createdAt: Date

    init(
        id: String = UUID().uuidString,
        name: String,
        targetDurationMinutes: Int = 60,
        targetMuscles: [MuscleGroup] = [],
        notes: String = ""
    ) {
        self.id = id
        self.name = name
        self.status = .draft
        self.targetDurationMinutes = targetDurationMinutes
        self.targetMuscles = targetMuscles
        self.exerciseLogs = []
        self.notes = notes
        self.totalDurationSeconds = 0
        self.estimatedCalories = 0
        self.totalVolume = 0
        self.volumeUnit = "lb"
        self.createdAt = Date()
    }
}

@Model
final class ExerciseLog {
    @Attribute(.unique) var id: String
    var exerciseId: String
    var exerciseName: String
    var orderIndex: Int
    var targetMuscles: [MuscleGroup]
    @Relationship(deleteRule: .cascade) var sets: [SetLog]
    var notes: String
    var supersetGroupId: String?
    var session: WorkoutSession?

    init(id: String = UUID().uuidString, exerciseId: String, exerciseName: String, orderIndex: Int, targetMuscles: [MuscleGroup] = [], notes: String = "", supersetGroupId: String? = nil) {
        self.id = id
        self.exerciseId = exerciseId
        self.exerciseName = exerciseName
        self.orderIndex = orderIndex
        self.targetMuscles = targetMuscles
        self.sets = []
        self.notes = notes
        self.supersetGroupId = supersetGroupId
    }
}

enum SetType: String, Codable {
    case normal, warmup, dropset, timed, failure, restPause, widowmaker
}

@Model
final class SetLog {
    @Attribute(.unique) var id: String
    var orderIndex: Int
    var type: SetType
    var targetReps: Int?
    var completedReps: Int?
    var weight: Double?
    var weightUnit: String // "lb" or "kg"
    var durationSeconds: Int?
    var restSeconds: Int?
    var rir: Int? // reps in reserve
    var isCompleted: Bool
    var completedAt: Date?
    var exerciseLog: ExerciseLog?

    init(id: String = UUID().uuidString, orderIndex: Int, type: SetType = .normal, targetReps: Int? = nil, weight: Double? = nil, weightUnit: String = "lb", durationSeconds: Int? = nil, restSeconds: Int? = 90) {
        self.id = id
        self.orderIndex = orderIndex
        self.type = type
        self.targetReps = targetReps
        self.weight = weight
        self.weightUnit = weightUnit
        self.durationSeconds = durationSeconds
        self.restSeconds = restSeconds
        self.isCompleted = false
    }
}
