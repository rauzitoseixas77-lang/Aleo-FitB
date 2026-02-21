import Foundation
@testable import Aleo_FitB

/// In-memory mock of HealthDataProviding for unit tests.
/// Stores data in arrays — no SwiftData context needed.
@MainActor
final class MockHealthDataStore: HealthDataProviding {

    // MARK: - Storage

    var labs: [LabResult] = []
    var biometrics: [BiometricReading] = []
    var geneticVariants: [GeneticVariant] = []
    var medications: [MedicationRecord] = []
    var doses: [MedicationDose] = []
    var dashboardSnapshot: HealthDashboardSnapshot = .empty

    // MARK: - Call Tracking

    var fetchLatestLabsCallCount = 0
    var fetchLatestBiometricsCallCount = 0
    var fetchActiveMedicationsCallCount = 0
    var fetchDashboardSnapshotCallCount = 0
    var saveLabsCallCount = 0
    var saveBiometricsCallCount = 0
    var saveGeneticVariantsCallCount = 0
    var saveMedicationCallCount = 0
    var recordDoseCallCount = 0

    // MARK: - Error Simulation

    var shouldThrowOnSave = false
    var saveError: Error = NSError(domain: "MockError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Mock save error"])

    // MARK: - Lab Data

    func fetchLatestLabs(limit: Int) async -> [LabResult] {
        fetchLatestLabsCallCount += 1
        return Array(labs.prefix(limit))
    }

    func fetchLabHistory(for testName: String, days: Int) async -> [LabResult] {
        labs.filter { $0.testName == testName }
    }

    func saveLabs(_ newLabs: [LabResult]) async throws {
        saveLabsCallCount += 1
        if shouldThrowOnSave { throw saveError }
        labs.append(contentsOf: newLabs)
    }

    // MARK: - Biometrics

    func fetchLatestBiometrics() async -> [BiometricReading] {
        fetchLatestBiometricsCallCount += 1
        return biometrics
    }

    func fetchBiometricHistory(type: BiometricType, days: Int) async -> [BiometricReading] {
        biometrics.filter { $0.type == type }
    }

    func saveBiometrics(_ readings: [BiometricReading]) async throws {
        saveBiometricsCallCount += 1
        if shouldThrowOnSave { throw saveError }
        biometrics.append(contentsOf: readings)
    }

    // MARK: - Genetics

    func fetchGeneticVariants(category: String?) async -> [GeneticVariant] {
        if let category {
            return geneticVariants.filter { $0.traitCategory == category }
        }
        return geneticVariants
    }

    func saveGeneticVariants(_ variants: [GeneticVariant]) async throws {
        saveGeneticVariantsCallCount += 1
        if shouldThrowOnSave { throw saveError }
        geneticVariants.append(contentsOf: variants)
    }

    func geneticVariantCount() async -> Int {
        geneticVariants.count
    }

    // MARK: - Medications

    func fetchActiveMedications() async -> [MedicationRecord] {
        fetchActiveMedicationsCallCount += 1
        return medications.filter { $0.isActive }
    }

    func fetchDoseHistory(for medicationId: String, days: Int) async -> [MedicationDose] {
        doses.filter { $0.medication?.id == medicationId }
    }

    func recordDose(_ dose: MedicationDose) async throws {
        recordDoseCallCount += 1
        if shouldThrowOnSave { throw saveError }
        doses.append(dose)
    }

    func saveMedication(_ medication: MedicationRecord) async throws {
        saveMedicationCallCount += 1
        if shouldThrowOnSave { throw saveError }
        medications.append(medication)
    }

    // MARK: - Dashboard

    func fetchDashboardSnapshot() async -> HealthDashboardSnapshot {
        fetchDashboardSnapshotCallCount += 1
        return dashboardSnapshot
    }
}
