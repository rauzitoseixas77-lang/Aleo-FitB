import Foundation
import SwiftData

// MARK: - Dashboard Snapshot

/// Pre-computed health dashboard data. Fetched once per tab switch, passed as value type to cards.
struct HealthDashboardSnapshot: Sendable {
    let latestLabs: [LabSummaryItem]
    let labAlerts: [LabAlertItem]
    let biometricSummary: [BiometricSummaryItem]
    let medicationAdherence: Double?
    let activeMedicationCount: Int
    let sleepScore: Double?
    let workoutSummary: WorkoutSummaryData
    let bodyComposition: BodyCompositionData
    let geneticVariantCount: Int
    let lastUpdated: Date

    struct LabSummaryItem: Sendable, Identifiable {
        let id: String
        let testName: String
        let value: Double
        let unit: String
        let status: LabStatus
        let category: LabCategory
        let collectedAt: Date
    }

    struct LabAlertItem: Sendable, Identifiable {
        let id: String
        let testName: String
        let value: Double
        let unit: String
        let status: LabStatus
        let explanation: String
    }

    struct BiometricSummaryItem: Sendable, Identifiable {
        var id: String { type.rawValue }
        let type: BiometricType
        let latestValue: Double
        let unit: String
        let trend: TrendDirection
    }

    struct WorkoutSummaryData: Sendable {
        let thisWeekCount: Int
        let weeklyGoal: Int
        let totalThisMonth: Int
    }

    struct BodyCompositionData: Sendable {
        let weight: Double?
        let weightUnit: String
        let bmi: Double?
        let bodyFat: Double?
    }

    static let empty = HealthDashboardSnapshot(
        latestLabs: [],
        labAlerts: [],
        biometricSummary: [],
        medicationAdherence: nil,
        activeMedicationCount: 0,
        sleepScore: nil,
        workoutSummary: WorkoutSummaryData(thisWeekCount: 0, weeklyGoal: 4, totalThisMonth: 0),
        bodyComposition: BodyCompositionData(weight: nil, weightUnit: "lb", bmi: nil, bodyFat: nil),
        geneticVariantCount: 0,
        lastUpdated: Date()
    )
}

// MARK: - Protocol

@MainActor
protocol HealthDataProviding: Sendable {
    // Lab data
    func fetchLatestLabs(limit: Int) async -> [LabResult]
    func fetchLabHistory(for testName: String, days: Int) async -> [LabResult]
    func saveLabs(_ labs: [LabResult]) async throws

    // Biometrics
    func fetchLatestBiometrics() async -> [BiometricReading]
    func fetchBiometricHistory(type: BiometricType, days: Int) async -> [BiometricReading]
    func saveBiometrics(_ readings: [BiometricReading]) async throws

    // Genetics
    func fetchGeneticVariants(category: String?) async -> [GeneticVariant]
    func saveGeneticVariants(_ variants: [GeneticVariant]) async throws
    func geneticVariantCount() async -> Int

    // Medications
    func fetchActiveMedications() async -> [MedicationRecord]
    func fetchDoseHistory(for medicationId: String, days: Int) async -> [MedicationDose]
    func recordDose(_ dose: MedicationDose) async throws
    func saveMedication(_ medication: MedicationRecord) async throws

    // Dashboard (Issue 16 — eagerly-loaded snapshot)
    func fetchDashboardSnapshot() async -> HealthDashboardSnapshot
}
