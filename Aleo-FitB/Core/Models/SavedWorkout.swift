import Foundation
import SwiftData

enum SavedWorkoutLoadMode: String, Codable {
    case exact // maintain exact sets/reps/weight
    case regenerateSetsReps // regenerate sets and reps, keep exercises
    case regenerateWeightOnly // keep sets/reps, recalculate weight
}

@Model
final class SavedWorkout {
    @Attribute(.unique) var id: String
    var name: String
    var exercises: [SavedExercise]
    var targetMuscles: [MuscleGroup]
    var estimatedDurationMinutes: Int
    var goal: TrainingGoal
    var isOnDemand: Bool = false
    var splitType: TrainingSplit = TrainingSplit.abcSplit
    var rotationIndex: Int = 0
    var createdAt: Date

    init(id: String = UUID().uuidString, name: String, exercises: [SavedExercise] = [], targetMuscles: [MuscleGroup] = [], estimatedDurationMinutes: Int = 60, goal: TrainingGoal = .hypertrophy, isOnDemand: Bool = false, splitType: TrainingSplit = .abcSplit, rotationIndex: Int = 0) {
        self.id = id
        self.name = name
        self.exercises = exercises
        self.targetMuscles = targetMuscles
        self.estimatedDurationMinutes = estimatedDurationMinutes
        self.goal = goal
        self.isOnDemand = isOnDemand
        self.splitType = splitType
        self.rotationIndex = rotationIndex
        self.createdAt = Date()
    }
}

struct SavedExercise: Codable {
    var exerciseId: String
    var exerciseName: String
    var sets: Int
    var reps: Int
    var weight: Double?
    var weightUnit: String
    var restSeconds: Int
    var setType: SetType
    var notes: String
    var equipment: ExerciseEquipment

    init(exerciseId: String, exerciseName: String, sets: Int, reps: Int, weight: Double? = nil, weightUnit: String = "lb", restSeconds: Int = 90, setType: SetType = .normal, notes: String = "", equipment: ExerciseEquipment = .dumbbell) {
        self.exerciseId = exerciseId
        self.exerciseName = exerciseName
        self.sets = sets
        self.reps = reps
        self.weight = weight
        self.weightUnit = weightUnit
        self.restSeconds = restSeconds
        self.setType = setType
        self.notes = notes
        self.equipment = equipment
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        exerciseId = try container.decode(String.self, forKey: .exerciseId)
        exerciseName = try container.decode(String.self, forKey: .exerciseName)
        sets = try container.decode(Int.self, forKey: .sets)
        reps = try container.decode(Int.self, forKey: .reps)
        weight = try container.decodeIfPresent(Double.self, forKey: .weight)
        weightUnit = try container.decodeIfPresent(String.self, forKey: .weightUnit) ?? "lb"
        restSeconds = try container.decodeIfPresent(Int.self, forKey: .restSeconds) ?? 90
        setType = try container.decodeIfPresent(SetType.self, forKey: .setType) ?? .normal
        notes = try container.decodeIfPresent(String.self, forKey: .notes) ?? ""
        equipment = try container.decodeIfPresent(ExerciseEquipment.self, forKey: .equipment) ?? .dumbbell
    }
}
