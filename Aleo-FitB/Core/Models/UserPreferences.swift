import Foundation
import SwiftData

enum WeightUnit: String, Codable, CaseIterable {
    case lb, kg
    var displayName: String { rawValue.uppercased() }
}

@Model
final class UserPreferences {
    @Attribute(.unique) var id: String
    var hasCompletedOnboarding: Bool
    var displayName: String
    var weightUnit: WeightUnit
    var bodyWeightKg: Double?
    var weekStartDay: Int // 1=Sunday, 2=Monday
    var weeklyWorkoutGoal: Int
    var healthKitEnabled: Bool
    var notificationsEnabled: Bool
    var restTimerSeconds: Int
    var restTimerVibration: Bool
    var restTimerSound: Bool

    // Injury/Limitations
    var excludedExerciseIds: [String]
    var excludedMuscleGroups: [String]
    var recommendMoreExerciseIds: [String]
    var recommendLessExerciseIds: [String]

    // Health & Data Ingestion
    var geneticDataImported: Bool
    var labSyncEnabled: Bool
    var sleepSyncEnabled: Bool
    var biometricSyncEnabled: Bool
    var medicationRemindersEnabled: Bool
    var healthKitCategories: [String]

    init(id: String = "default") {
        self.id = id
        self.hasCompletedOnboarding = false
        self.displayName = ""
        self.weightUnit = .lb
        self.weekStartDay = 2 // Monday
        self.weeklyWorkoutGoal = 4
        self.healthKitEnabled = false
        self.notificationsEnabled = false
        self.restTimerSeconds = 90
        self.restTimerVibration = true
        self.restTimerSound = true
        self.excludedExerciseIds = []
        self.excludedMuscleGroups = []
        self.recommendMoreExerciseIds = []
        self.recommendLessExerciseIds = []
        self.geneticDataImported = false
        self.labSyncEnabled = false
        self.sleepSyncEnabled = false
        self.biometricSyncEnabled = false
        self.medicationRemindersEnabled = false
        self.healthKitCategories = []
    }
}
