import Foundation
import SwiftData

enum ExerciseEquipment: String, Codable, CaseIterable, Identifiable {
    case barbell, dumbbell, cable, machine, bodyweight, kettlebell, resistanceBand, smithMachine, trapBar, ezBar
    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .resistanceBand: return "Resistance Band"
        case .smithMachine: return "Smith Machine"
        case .trapBar: return "Trap Bar"
        case .ezBar: return "EZ Bar"
        default: return rawValue.capitalized
        }
    }
}

enum ExerciseMovement: String, Codable {
    case compound, isolation
}

@Model
final class Exercise {
    @Attribute(.unique) var id: String
    var name: String
    var primaryMuscles: [MuscleGroup]
    var secondaryMuscles: [MuscleGroup]
    var equipment: ExerciseEquipment
    var movement: ExerciseMovement
    var instructions: String
    var isBodyweight: Bool
    var isUnilateral: Bool

    init(id: String = UUID().uuidString, name: String, primaryMuscles: [MuscleGroup], secondaryMuscles: [MuscleGroup] = [], equipment: ExerciseEquipment, movement: ExerciseMovement, instructions: String = "", isBodyweight: Bool = false, isUnilateral: Bool = false) {
        self.id = id
        self.name = name
        self.primaryMuscles = primaryMuscles
        self.secondaryMuscles = secondaryMuscles
        self.equipment = equipment
        self.movement = movement
        self.instructions = instructions
        self.isBodyweight = isBodyweight
        self.isUnilateral = isUnilateral
    }
}
