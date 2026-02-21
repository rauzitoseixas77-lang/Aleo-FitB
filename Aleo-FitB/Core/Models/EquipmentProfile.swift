import Foundation
import SwiftData

@Model
final class EquipmentProfile {
    @Attribute(.unique) var id: String
    var name: String
    var availableEquipment: [ExerciseEquipment]
    var availablePlatesLb: [Double] // e.g. [45, 25, 10, 5, 2.5]
    var availablePlatesKg: [Double]
    var barbellWeightLb: Double
    var barbellWeightKg: Double
    var hasCollars: Bool
    var collarWeightLb: Double
    var isDefault: Bool

    init(id: String = UUID().uuidString, name: String = "My Gym", availableEquipment: [ExerciseEquipment] = ExerciseEquipment.allCases.map { $0 }, availablePlatesLb: [Double] = [45, 25, 10, 5, 2.5], availablePlatesKg: [Double] = [20, 10, 5, 2.5, 1.25], barbellWeightLb: Double = 45, barbellWeightKg: Double = 20, hasCollars: Bool = false, collarWeightLb: Double = 0, isDefault: Bool = true) {
        self.id = id
        self.name = name
        self.availableEquipment = availableEquipment
        self.availablePlatesLb = availablePlatesLb
        self.availablePlatesKg = availablePlatesKg
        self.barbellWeightLb = barbellWeightLb
        self.barbellWeightKg = barbellWeightKg
        self.hasCollars = hasCollars
        self.collarWeightLb = collarWeightLb
        self.isDefault = isDefault
    }
}
