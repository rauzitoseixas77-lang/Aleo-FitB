import Foundation
import SwiftData
import os

private let logger = Logger(subsystem: "com.aleo.healthcoach", category: "HealthDataStore")

/// Concrete implementation of `HealthDataProviding` backed by SwiftData `ModelContext`.
/// All methods use predicated fetches with date limits for performance.
@MainActor
final class LiveHealthDataStore: HealthDataProviding {
    private let modelContainer: ModelContainer

    private var modelContext: ModelContext {
        modelContainer.mainContext
    }

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
    }

    // MARK: - Lab Data

    func fetchLatestLabs(limit: Int) async -> [LabResult] {
        var descriptor = FetchDescriptor<LabResult>(
            sortBy: [SortDescriptor(\.collectedAt, order: .reverse)]
        )
        descriptor.fetchLimit = limit

        do {
            return try modelContext.fetch(descriptor)
        } catch {
            logger.error("Failed to fetch latest labs: \(error.localizedDescription)")
            return []
        }
    }

    func fetchLabHistory(for testName: String, days: Int) async -> [LabResult] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()

        var descriptor = FetchDescriptor<LabResult>(
            predicate: #Predicate { $0.testName == testName && $0.collectedAt >= cutoff },
            sortBy: [SortDescriptor(\.collectedAt, order: .forward)]
        )
        descriptor.fetchLimit = 365 // Safety cap

        do {
            return try modelContext.fetch(descriptor)
        } catch {
            logger.error("Failed to fetch lab history for \(testName): \(error.localizedDescription)")
            return []
        }
    }

    func saveLabs(_ labs: [LabResult]) async throws {
        for lab in labs {
            modelContext.insert(lab)
        }
        try modelContext.save()
    }

    // MARK: - Biometrics

    func fetchLatestBiometrics() async -> [BiometricReading] {
        // Fetch the most recent reading for each biometric type
        var allReadings: [BiometricReading] = []

        for type in BiometricType.allCases {
            var descriptor = FetchDescriptor<BiometricReading>(
                predicate: #Predicate { $0.typeRaw == type.rawValue },
                sortBy: [SortDescriptor(\.recordedAt, order: .reverse)]
            )
            descriptor.fetchLimit = 1

            do {
                if let latest = try modelContext.fetch(descriptor).first {
                    allReadings.append(latest)
                }
            } catch {
                logger.error("Failed to fetch latest \(type.displayName): \(error.localizedDescription)")
            }
        }

        return allReadings
    }

    func fetchBiometricHistory(type: BiometricType, days: Int) async -> [BiometricReading] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        let typeRaw = type.rawValue

        var descriptor = FetchDescriptor<BiometricReading>(
            predicate: #Predicate { $0.typeRaw == typeRaw && $0.recordedAt >= cutoff },
            sortBy: [SortDescriptor(\.recordedAt, order: .forward)]
        )
        descriptor.fetchLimit = 1000 // Safety cap

        do {
            return try modelContext.fetch(descriptor)
        } catch {
            logger.error("Failed to fetch biometric history for \(type.displayName): \(error.localizedDescription)")
            return []
        }
    }

    func saveBiometrics(_ readings: [BiometricReading]) async throws {
        for reading in readings {
            modelContext.insert(reading)
        }
        try modelContext.save()
    }

    // MARK: - Genetics

    func fetchGeneticVariants(category: String?) async -> [GeneticVariant] {
        var descriptor: FetchDescriptor<GeneticVariant>

        if let category {
            descriptor = FetchDescriptor<GeneticVariant>(
                predicate: #Predicate { $0.traitCategory == category },
                sortBy: [SortDescriptor(\.gene)]
            )
        } else {
            descriptor = FetchDescriptor<GeneticVariant>(
                sortBy: [SortDescriptor(\.gene)]
            )
        }

        do {
            return try modelContext.fetch(descriptor)
        } catch {
            logger.error("Failed to fetch genetic variants: \(error.localizedDescription)")
            return []
        }
    }

    func saveGeneticVariants(_ variants: [GeneticVariant]) async throws {
        for variant in variants {
            modelContext.insert(variant)
        }
        try modelContext.save()
    }

    func geneticVariantCount() async -> Int {
        let descriptor = FetchDescriptor<GeneticVariant>()
        do {
            return try modelContext.fetchCount(descriptor)
        } catch {
            logger.error("Failed to count genetic variants: \(error.localizedDescription)")
            return 0
        }
    }

    // MARK: - Medications

    func fetchActiveMedications() async -> [MedicationRecord] {
        let descriptor = FetchDescriptor<MedicationRecord>(
            predicate: #Predicate { $0.isActive },
            sortBy: [SortDescriptor(\.name)]
        )

        do {
            return try modelContext.fetch(descriptor)
        } catch {
            logger.error("Failed to fetch active medications: \(error.localizedDescription)")
            return []
        }
    }

    func fetchDoseHistory(for medicationId: String, days: Int) async -> [MedicationDose] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()

        var descriptor = FetchDescriptor<MedicationDose>(
            predicate: #Predicate { $0.scheduledAt >= cutoff },
            sortBy: [SortDescriptor(\.scheduledAt, order: .reverse)]
        )
        descriptor.fetchLimit = 500

        do {
            // Filter by medication ID in-memory since SwiftData doesn't support
            // relationship-based predicates well in all cases
            let allDoses = try modelContext.fetch(descriptor)
            return allDoses.filter { $0.medication?.id == medicationId }
        } catch {
            logger.error("Failed to fetch dose history: \(error.localizedDescription)")
            return []
        }
    }

    func recordDose(_ dose: MedicationDose) async throws {
        modelContext.insert(dose)
        try modelContext.save()
    }

    func saveMedication(_ medication: MedicationRecord) async throws {
        modelContext.insert(medication)
        try modelContext.save()
    }

    // MARK: - Dashboard Snapshot (Issue 16)

    func fetchDashboardSnapshot() async -> HealthDashboardSnapshot {
        let calendar = Calendar.current
        let now = Date()

        // --- Labs (latest 5 + alerts) ---
        let latestLabs = await fetchLatestLabs(limit: 5)

        let labSummaryItems = latestLabs.map { lab in
            HealthDashboardSnapshot.LabSummaryItem(
                id: lab.id,
                testName: lab.testName,
                value: lab.value,
                unit: lab.unit,
                status: lab.status,
                category: lab.category,
                collectedAt: lab.collectedAt
            )
        }

        // Alerts: any out-of-range labs from the last 90 days
        let alertCutoff = calendar.date(byAdding: .day, value: -90, to: now) ?? now
        var alertDescriptor = FetchDescriptor<LabResult>(
            predicate: #Predicate { $0.collectedAt >= alertCutoff && ($0.statusRaw == "high" || $0.statusRaw == "low" || $0.statusRaw == "critical") },
            sortBy: [SortDescriptor(\.collectedAt, order: .reverse)]
        )
        alertDescriptor.fetchLimit = 10

        let alertLabs = (try? modelContext.fetch(alertDescriptor)) ?? []
        let labAlertItems = alertLabs.map { lab in
            HealthDashboardSnapshot.LabAlertItem(
                id: lab.id,
                testName: lab.testName,
                value: lab.value,
                unit: lab.unit,
                status: lab.status,
                explanation: Self.explanation(for: lab)
            )
        }

        // --- Biometrics (latest of each type + trend) ---
        let biometricReadings = await fetchLatestBiometrics()
        var biometricSummary: [HealthDashboardSnapshot.BiometricSummaryItem] = []

        for reading in biometricReadings {
            let trend = await computeTrend(for: reading.type, days: 7)
            biometricSummary.append(HealthDashboardSnapshot.BiometricSummaryItem(
                type: reading.type,
                latestValue: reading.value,
                unit: reading.unit,
                trend: trend
            ))
        }

        // --- Medication Adherence (7-day window) ---
        let meds = await fetchActiveMedications()
        let activeMedicationCount = meds.count
        let medicationAdherence: Double? = meds.isEmpty ? nil : {
            let totalAdherence = meds.reduce(0.0) { $0 + $1.adherenceRate(days: 7) }
            return totalAdherence / Double(meds.count)
        }()

        // --- Workouts (this week + this month) ---
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
        let monthStart = calendar.dateInterval(of: .month, for: now)?.start ?? now

        var weekDescriptor = FetchDescriptor<WorkoutSession>(
            predicate: #Predicate { $0.startedAt != nil && $0.startedAt! >= weekStart }
        )
        weekDescriptor.fetchLimit = 50
        let weekSessions = (try? modelContext.fetch(weekDescriptor)) ?? []
        let thisWeekCount = weekSessions.filter { $0.status == .completed }.count

        var monthDescriptor = FetchDescriptor<WorkoutSession>(
            predicate: #Predicate { $0.startedAt != nil && $0.startedAt! >= monthStart }
        )
        monthDescriptor.fetchLimit = 100
        let monthSessions = (try? modelContext.fetch(monthDescriptor)) ?? []
        let totalThisMonth = monthSessions.filter { $0.status == .completed }.count

        // Get weekly goal from preferences
        let prefsDescriptor = FetchDescriptor<UserPreferences>()
        let weeklyGoal = (try? modelContext.fetch(prefsDescriptor).first?.weeklyWorkoutGoal) ?? 4
        let weightUnit = (try? modelContext.fetch(prefsDescriptor).first?.weightUnit.rawValue) ?? "lb"

        // --- Body Composition (latest weight, BMI, body fat) ---
        let bodyWeight: Double? = try? await modelContext.fetch(
            FetchDescriptor<UserPreferences>()
        ).first?.bodyWeightKg
        let bmi: Double? = nil // TODO: Compute from weight + height when available
        let bodyFat: Double? = nil // TODO: Fetch from HealthKit body fat %

        // --- Genetic variant count ---
        let variantCount = await geneticVariantCount()

        // --- Sleep Score ---
        // TODO: Integrate with HealthKit sleep data
        let sleepScore: Double? = nil

        return HealthDashboardSnapshot(
            latestLabs: labSummaryItems,
            labAlerts: labAlertItems,
            biometricSummary: biometricSummary,
            medicationAdherence: medicationAdherence,
            activeMedicationCount: activeMedicationCount,
            sleepScore: sleepScore,
            workoutSummary: HealthDashboardSnapshot.WorkoutSummaryData(
                thisWeekCount: thisWeekCount,
                weeklyGoal: weeklyGoal,
                totalThisMonth: totalThisMonth
            ),
            bodyComposition: HealthDashboardSnapshot.BodyCompositionData(
                weight: bodyWeight,
                weightUnit: weightUnit,
                bmi: bmi,
                bodyFat: bodyFat
            ),
            geneticVariantCount: variantCount,
            lastUpdated: now
        )
    }

    // MARK: - Private Helpers

    /// Compute a simple trend direction from the last N days of biometric data.
    private func computeTrend(for type: BiometricType, days: Int) async -> TrendDirection {
        let history = await fetchBiometricHistory(type: type, days: days)
        guard history.count >= 2 else { return .stable }

        // Compare first half average to second half average
        let midpoint = history.count / 2
        let firstHalf = Array(history.prefix(midpoint))
        let secondHalf = Array(history.suffix(from: midpoint))

        let firstAvg = firstHalf.reduce(0.0) { $0 + $1.value } / Double(firstHalf.count)
        let secondAvg = secondHalf.reduce(0.0) { $0 + $1.value } / Double(secondHalf.count)

        let changePercent = abs(secondAvg - firstAvg) / firstAvg
        let threshold = 0.05 // 5% change needed to register a trend

        if changePercent < threshold { return .stable }
        return secondAvg > firstAvg ? .up : .down
    }

    /// Generate a human-readable explanation for an out-of-range lab result.
    private static func explanation(for lab: LabResult) -> String {
        let rangeDesc = lab.normalRangeDescription ?? "standard range"

        switch lab.status {
        case .critical:
            return "\(lab.testName) is critically \(lab.value < (lab.normalRangeLow ?? 0) ? "low" : "high") at \(String(format: "%.1f", lab.value)) \(lab.unit). Normal range: \(rangeDesc). Consult your healthcare provider."
        case .high:
            return "\(lab.testName) is elevated at \(String(format: "%.1f", lab.value)) \(lab.unit). Normal range: \(rangeDesc)."
        case .low:
            return "\(lab.testName) is below normal at \(String(format: "%.1f", lab.value)) \(lab.unit). Normal range: \(rangeDesc)."
        case .normal:
            return "\(lab.testName) is within normal range."
        }
    }
}
