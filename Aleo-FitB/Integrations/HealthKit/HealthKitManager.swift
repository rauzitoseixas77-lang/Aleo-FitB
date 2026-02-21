import Foundation
import HealthKit

final class LiveHealthKitManager: HealthKitManaging, @unchecked Sendable {
    private let store = HKHealthStore()

    func requestAuthorization() async throws {
        guard HKHealthStore.isHealthDataAvailable() else { return }

        let writeTypes: Set<HKSampleType> = [
            HKQuantityType.workoutType(),
            HKQuantityType(.activeEnergyBurned),
        ]

        let readTypes: Set<HKObjectType> = [
            HKQuantityType(.bodyMass),
            HKQuantityType(.activeEnergyBurned),
        ]

        try await store.requestAuthorization(toShare: writeTypes, read: readTypes)
    }

    func writeWorkout(data: WorkoutHealthData) async throws {
        let config = HKWorkoutConfiguration()
        config.activityType = .traditionalStrengthTraining

        let builder = HKWorkoutBuilder(healthStore: store, configuration: config, device: .local())
        try await builder.beginCollection(at: data.startedAt)

        let energy = HKQuantity(unit: .kilocalorie(), doubleValue: data.estimatedCalories)
        let energySample = HKQuantitySample(
            type: HKQuantityType(.activeEnergyBurned),
            quantity: energy,
            start: data.startedAt,
            end: data.completedAt
        )
        try await builder.addSamples([energySample])
        try await builder.endCollection(at: data.completedAt)

        try await builder.addMetadata([
            "AleoSessionId": data.id,
            "AleoName": data.name,
        ])

        try await builder.finishWorkout()
    }

    func readBodyWeight() async throws -> Double? {
        let type = HKQuantityType(.bodyMass)
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)

        return try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(sampleType: type, predicate: nil, limit: 1, sortDescriptors: [sort]) { _, samples, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                let weight = (samples?.first as? HKQuantitySample)?
                    .quantity.doubleValue(for: .gramUnit(with: .kilo))
                continuation.resume(returning: weight)
            }
            store.execute(query)
        }
    }
}

final class MockHealthKitManager: HealthKitManaging, @unchecked Sendable {
    var authorizationRequested = false
    var writtenSessions: [String] = []
    var mockBodyWeight: Double? = 80.0

    func requestAuthorization() async throws {
        authorizationRequested = true
    }

    func writeWorkout(data: WorkoutHealthData) async throws {
        writtenSessions.append(data.id)
    }

    func readBodyWeight() async throws -> Double? {
        mockBodyWeight
    }
}
