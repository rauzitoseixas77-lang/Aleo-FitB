import Foundation
import SwiftData
@testable import Aleo_FitB

/// Creates an in-memory ModelContainer with all app models registered.
/// Use this in tests that need real SwiftData persistence without touching disk.
func makeInMemoryContainer() throws -> ModelContainer {
    let schema = Schema([
        // Workout & Training
        Exercise.self,
        TrainingPlan.self,
        EquipmentProfile.self,
        WorkoutSession.self,
        ExerciseLog.self,
        SetLog.self,
        RecoveryState.self,
        UserPreferences.self,
        SavedWorkout.self,
        Milestone.self,
        ExerciseProgressSnapshot.self,
        // Health & Medications
        LabResult.self,
        GeneticVariant.self,
        BiometricReading.self,
        MedicationRecord.self,
        MedicationDose.self,
    ])
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    return try ModelContainer(for: schema, configurations: [config])
}
