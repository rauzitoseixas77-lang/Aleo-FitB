import SwiftData
import Foundation
import os

private let logger = Logger(subsystem: "com.aleo.healthcoach", category: "Persistence")

enum PersistenceController {
    /// Whether the last launch required a database reset due to migration failure.
    /// Check this at app startup to inform the user if their data was lost.
    static var didResetDatabase: Bool {
        UserDefaults.standard.bool(forKey: "IronForge_DidResetDatabase")
    }

    static func clearResetFlag() {
        UserDefaults.standard.removeObject(forKey: "IronForge_DidResetDatabase")
    }

    static func makeContainer() throws -> ModelContainer {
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

        let config = ModelConfiguration(
            "IronForge",
            schema: schema,
            isStoredInMemoryOnly: false,
            allowsSave: true
        )

        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            logger.error("SwiftData migration failed: \(error.localizedDescription)")

            let url = config.url
            let fileManager = FileManager.default
            let directory = url.deletingLastPathComponent()
            let storeName = url.deletingPathExtension().lastPathComponent

            // Back up old store files before deleting
            let backupDir = directory.appendingPathComponent("IronForge_Backup_\(Int(Date().timeIntervalSince1970))")
            try? fileManager.createDirectory(at: backupDir, withIntermediateDirectories: true)

            for suffix in ["", "-shm", "-wal"] {
                let fileURL = directory.appendingPathComponent(storeName + ".store" + suffix)
                if fileManager.fileExists(atPath: fileURL.path) {
                    let backupURL = backupDir.appendingPathComponent(fileURL.lastPathComponent)
                    try? fileManager.copyItem(at: fileURL, to: backupURL)
                    try? fileManager.removeItem(at: fileURL)
                }
            }

            logger.warning("Old database backed up to \(backupDir.lastPathComponent) and reset")
            UserDefaults.standard.set(true, forKey: "IronForge_DidResetDatabase")

            return try ModelContainer(for: schema, configurations: [config])
        }
    }

    static func makePreviewContainer() throws -> ModelContainer {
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

        let config = ModelConfiguration(
            "IronForgePreview",
            schema: schema,
            isStoredInMemoryOnly: true
        )

        return try ModelContainer(for: schema, configurations: [config])
    }
}
