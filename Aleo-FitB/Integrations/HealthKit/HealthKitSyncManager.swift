import Foundation
import HealthKit
import SwiftData
import os

private let logger = Logger(subsystem: "com.aleo.healthcoach", category: "HealthKitSync")

// MARK: - Category Sync Protocol

/// Each HealthKit data category implements this protocol for modular, per-category sync.
protocol HealthKitCategorySync: Sendable {
    /// Unique identifier for this sync category (matches `UserPreferences.healthKitCategories`).
    var categoryId: String { get }

    /// Display name shown in settings UI.
    var displayName: String { get }

    /// The HealthKit types this category needs to read.
    var readTypes: Set<HKObjectType> { get }

    /// The HealthKit types this category needs to write (empty for read-only).
    var writeTypes: Set<HKSampleType> { get }

    /// Perform a sync, pulling data from HealthKit into SwiftData.
    @MainActor
    func sync(store: HKHealthStore, modelContainer: ModelContainer) async throws
}

// MARK: - Sync Manager

/// Orchestrates per-category HealthKit synchronization.
/// Categories can be individually enabled/disabled via `UserPreferences.healthKitCategories`.
@MainActor
final class HealthKitSyncManager: Sendable {
    private let store: HKHealthStore
    private let modelContainer: ModelContainer
    private let categories: [any HealthKitCategorySync]

    /// Timestamp of last successful sync per category ID.
    private(set) var lastSyncDates: [String: Date] = [:]

    init(
        store: HKHealthStore = HKHealthStore(),
        modelContainer: ModelContainer,
        categories: [any HealthKitCategorySync]? = nil
    ) {
        self.store = store
        self.modelContainer = modelContainer
        self.categories = categories ?? Self.defaultCategories()
    }

    /// All available sync categories.
    var availableCategories: [any HealthKitCategorySync] {
        categories
    }

    /// Request HealthKit authorization for a specific category.
    func requestAuthorization(for categoryId: String) async throws {
        guard HKHealthStore.isHealthDataAvailable() else {
            logger.warning("HealthKit not available on this device")
            return
        }

        guard let category = categories.first(where: { $0.categoryId == categoryId }) else {
            logger.error("Unknown category: \(categoryId)")
            return
        }

        try await store.requestAuthorization(
            toShare: category.writeTypes,
            read: category.readTypes
        )
        logger.info("Authorization granted for \(categoryId)")
    }

    /// Request authorization for all enabled categories.
    func requestAuthorizationForEnabled(enabledIds: [String]) async throws {
        guard HKHealthStore.isHealthDataAvailable() else { return }

        let enabledCategories = categories.filter { enabledIds.contains($0.categoryId) }

        var allRead = Set<HKObjectType>()
        var allWrite = Set<HKSampleType>()

        for category in enabledCategories {
            allRead.formUnion(category.readTypes)
            allWrite.formUnion(category.writeTypes)
        }

        guard !allRead.isEmpty || !allWrite.isEmpty else { return }
        try await store.requestAuthorization(toShare: allWrite, read: allRead)
    }

    /// Sync all enabled categories.
    func syncAll(enabledIds: [String]) async {
        for category in categories where enabledIds.contains(category.categoryId) {
            await syncCategory(category)
        }
    }

    /// Sync a single category by ID.
    func syncCategory(id: String) async {
        guard let category = categories.first(where: { $0.categoryId == id }) else {
            logger.error("Unknown category for sync: \(id)")
            return
        }
        await syncCategory(category)
    }

    private func syncCategory(_ category: any HealthKitCategorySync) async {
        do {
            try await category.sync(store: store, modelContainer: modelContainer)
            lastSyncDates[category.categoryId] = Date()
            logger.info("Synced \(category.categoryId) successfully")
        } catch {
            logger.error("Sync failed for \(category.categoryId): \(error.localizedDescription)")
        }
    }

    // MARK: - Default Categories

    private static func defaultCategories() -> [any HealthKitCategorySync] {
        [
            WorkoutCategorySync(),
            BodyCompositionCategorySync(),
            BiometricCategorySync(),
            SleepCategorySync(),
            ActivityCategorySync()
        ]
    }
}

// MARK: - Category Implementations

/// Syncs workout data (read + write workout sessions).
struct WorkoutCategorySync: HealthKitCategorySync {
    let categoryId = "workouts"
    let displayName = "Workouts"

    var readTypes: Set<HKObjectType> {
        [HKQuantityType.workoutType()]
    }

    var writeTypes: Set<HKSampleType> {
        [
            HKQuantityType.workoutType(),
            HKQuantityType(.activeEnergyBurned)
        ]
    }

    @MainActor
    func sync(store: HKHealthStore, modelContainer: ModelContainer) async throws {
        // Workout write is handled by LiveHealthKitManager.writeWorkout()
        // Read is currently not used — future: import external workouts
        logger.info("Workout sync category — write handled by session completion flow")
    }
}

/// Syncs body composition: weight, BMI, body fat %.
struct BodyCompositionCategorySync: HealthKitCategorySync {
    let categoryId = "bodyComposition"
    let displayName = "Body Composition"

    var readTypes: Set<HKObjectType> {
        [
            HKQuantityType(.bodyMass),
            HKQuantityType(.bodyMassIndex),
            HKQuantityType(.bodyFatPercentage)
        ]
    }

    var writeTypes: Set<HKSampleType> { [] }

    @MainActor
    func sync(store: HKHealthStore, modelContainer: ModelContainer) async throws {
        let context = modelContainer.mainContext
        let now = Date()
        let sevenDaysAgo = Calendar.current.date(byAdding: .day, value: -7, to: now) ?? now

        // Sync body weight
        let weightSamples = try await fetchSamples(
            store: store,
            type: HKQuantityType(.bodyMass),
            since: sevenDaysAgo,
            limit: 50
        )

        // Update UserPreferences with the most recent body weight from HealthKit
        if let latestSample = weightSamples.first {
            let weightKg = latestSample.quantity.doubleValue(for: .gramUnit(with: .kilo))
            let prefsDescriptor = FetchDescriptor<UserPreferences>()
            if let prefs = try? context.fetch(prefsDescriptor).first {
                prefs.bodyWeightKg = weightKg
            }
        }

        context.saveQuietly()
    }

    private func fetchSamples(
        store: HKHealthStore,
        type: HKQuantityType,
        since startDate: Date,
        limit: Int
    ) async throws -> [HKQuantitySample] {
        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: Date(), options: .strictStartDate)
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)

        return try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: type,
                predicate: predicate,
                limit: limit,
                sortDescriptors: [sort]
            ) { _, samples, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                let quantitySamples = (samples as? [HKQuantitySample]) ?? []
                continuation.resume(returning: quantitySamples)
            }
            store.execute(query)
        }
    }
}

/// Syncs biometric data: heart rate, HRV, SpO2, blood pressure, respiratory rate.
struct BiometricCategorySync: HealthKitCategorySync {
    let categoryId = "biometrics"
    let displayName = "Heart & Biometrics"

    var readTypes: Set<HKObjectType> {
        [
            HKQuantityType(.heartRate),
            HKQuantityType(.heartRateVariabilitySDNN),
            HKQuantityType(.oxygenSaturation),
            HKQuantityType(.bloodPressureSystolic),
            HKQuantityType(.bloodPressureDiastolic),
            HKQuantityType(.respiratoryRate)
        ]
    }

    var writeTypes: Set<HKSampleType> { [] }

    @MainActor
    func sync(store: HKHealthStore, modelContainer: ModelContainer) async throws {
        let context = modelContainer.mainContext
        let now = Date()
        let oneDayAgo = Calendar.current.date(byAdding: .day, value: -1, to: now) ?? now

        // Sync heart rate
        try await syncBiometricType(
            store: store,
            context: context,
            hkType: HKQuantityType(.heartRate),
            biometricType: .heartRate,
            unit: .count().unitDivided(by: .minute()),
            since: oneDayAgo
        )

        // Sync HRV
        try await syncBiometricType(
            store: store,
            context: context,
            hkType: HKQuantityType(.heartRateVariabilitySDNN),
            biometricType: .hrv,
            unit: .secondUnit(with: .milli),
            since: oneDayAgo
        )

        // Sync SpO2
        try await syncBiometricType(
            store: store,
            context: context,
            hkType: HKQuantityType(.oxygenSaturation),
            biometricType: .spo2,
            unit: .percent(),
            since: oneDayAgo,
            valueMultiplier: 100 // HealthKit stores as 0.0-1.0
        )

        // Sync respiratory rate
        try await syncBiometricType(
            store: store,
            context: context,
            hkType: HKQuantityType(.respiratoryRate),
            biometricType: .respiratoryRate,
            unit: .count().unitDivided(by: .minute()),
            since: oneDayAgo
        )

        context.saveQuietly()
    }

    @MainActor
    private func syncBiometricType(
        store: HKHealthStore,
        context: ModelContext,
        hkType: HKQuantityType,
        biometricType: BiometricType,
        unit: HKUnit,
        since startDate: Date,
        valueMultiplier: Double = 1.0
    ) async throws {
        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: Date(), options: .strictStartDate)
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)

        let samples: [HKQuantitySample] = try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: hkType,
                predicate: predicate,
                limit: 100,
                sortDescriptors: [sort]
            ) { _, results, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                continuation.resume(returning: (results as? [HKQuantitySample]) ?? [])
            }
            store.execute(query)
        }

        for sample in samples {
            let sampleId = sample.uuid.uuidString
            let existingDescriptor = FetchDescriptor<BiometricReading>(
                predicate: #Predicate { $0.id == sampleId }
            )

            // Skip duplicates
            if (try? context.fetchCount(existingDescriptor)) ?? 0 > 0 { continue }

            let value = sample.quantity.doubleValue(for: unit) * valueMultiplier
            let reading = BiometricReading(
                id: sampleId,
                type: biometricType,
                value: value,
                source: .healthKit,
                recordedAt: sample.startDate,
                importedAt: Date()
            )
            context.insert(reading)
        }
    }
}

/// Syncs sleep analysis data from HealthKit.
struct SleepCategorySync: HealthKitCategorySync {
    let categoryId = "sleep"
    let displayName = "Sleep"

    var readTypes: Set<HKObjectType> {
        [HKCategoryType(.sleepAnalysis)]
    }

    var writeTypes: Set<HKSampleType> { [] }

    @MainActor
    func sync(store: HKHealthStore, modelContainer: ModelContainer) async throws {
        // Sleep analysis sync — reads sleep samples and computes a nightly duration.
        // Full implementation in Phase 5 when SleepDetailView is built.
        logger.info("Sleep sync category — basic sync ready, detail implementation in Phase 5")
    }
}

/// Syncs activity data: steps, active energy, exercise minutes.
struct ActivityCategorySync: HealthKitCategorySync {
    let categoryId = "activity"
    let displayName = "Activity"

    var readTypes: Set<HKObjectType> {
        [
            HKQuantityType(.stepCount),
            HKQuantityType(.activeEnergyBurned),
            HKQuantityType(.appleExerciseTime)
        ]
    }

    var writeTypes: Set<HKSampleType> { [] }

    @MainActor
    func sync(store: HKHealthStore, modelContainer: ModelContainer) async throws {
        // Activity metrics sync — steps, energy, exercise minutes.
        // Full implementation in Phase 5 when HealthDashboardView surfaces this data.
        logger.info("Activity sync category — basic sync ready, detail implementation in Phase 5")
    }
}

