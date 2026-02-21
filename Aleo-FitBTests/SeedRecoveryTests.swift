import Testing
import Foundation
import SwiftData
@testable import Aleo_FitB

@Suite("Seed Recovery Tests")
struct SeedRecoveryTests {

    // MARK: - Exercise Seeder

    @Test("ExerciseSeeder: Fresh install seeds exercises")
    @MainActor
    func testExerciseSeederFreshInstall() throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)

        // Clear any version key to simulate fresh install
        UserDefaults.standard.removeObject(forKey: "ExerciseSeederVersion")

        try ExerciseSeeder.seedIfNeeded(context: context)

        let descriptor = FetchDescriptor<Exercise>()
        let count = try context.fetchCount(descriptor)
        #expect(count > 0, "Expected exercises to be seeded on fresh install")

        // Verify stored version was updated
        let storedVersion = UserDefaults.standard.integer(forKey: "ExerciseSeederVersion")
        #expect(storedVersion > 0, "Expected version key to be set after seeding")
    }

    @Test("ExerciseSeeder: Version match + data exists = no-op")
    @MainActor
    func testExerciseSeederVersionMatchWithData() throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)

        // First seed
        UserDefaults.standard.removeObject(forKey: "ExerciseSeederVersion")
        try ExerciseSeeder.seedIfNeeded(context: context)

        let descriptor = FetchDescriptor<Exercise>()
        let countAfterFirstSeed = try context.fetchCount(descriptor)

        // Second call should be a no-op
        try ExerciseSeeder.seedIfNeeded(context: context)

        let countAfterSecondCall = try context.fetchCount(descriptor)
        #expect(countAfterSecondCall == countAfterFirstSeed, "Expected no additional exercises on repeated call")
    }

    @Test("ExerciseSeeder: Version match + empty DB = forces re-seed")
    @MainActor
    func testExerciseSeederEmptyDbRecovery() throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)

        // Simulate the bug: version is set but DB is empty (schema migration cleared data)
        UserDefaults.standard.set(999, forKey: "ExerciseSeederVersion")

        try ExerciseSeeder.seedIfNeeded(context: context)

        let descriptor = FetchDescriptor<Exercise>()
        let count = try context.fetchCount(descriptor)
        #expect(count > 0, "Expected exercises to be re-seeded when DB is empty despite version match")
    }

    // MARK: - OnDemand Workout Seeder

    @Test("OnDemandWorkoutSeeder: Fresh install seeds workouts")
    @MainActor
    func testWorkoutSeederFreshInstall() throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)

        // Clear any version key
        UserDefaults.standard.removeObject(forKey: "OnDemandWorkoutSeederVersion")

        try OnDemandWorkoutSeeder.seedIfNeeded(context: context)

        let descriptor = FetchDescriptor<SavedWorkout>()
        let all = try context.fetch(descriptor)
        let onDemandCount = all.filter { $0.isOnDemand }.count
        #expect(onDemandCount > 0, "Expected on-demand workouts to be seeded on fresh install")
    }

    @Test("OnDemandWorkoutSeeder: Version match + empty DB = forces re-seed")
    @MainActor
    func testWorkoutSeederEmptyDbRecovery() throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)

        // Simulate the bug: version is set but DB is empty
        UserDefaults.standard.set(999, forKey: "OnDemandWorkoutSeederVersion")

        try OnDemandWorkoutSeeder.seedIfNeeded(context: context)

        let descriptor = FetchDescriptor<SavedWorkout>()
        let all = try context.fetch(descriptor)
        let onDemandCount = all.filter { $0.isOnDemand }.count
        #expect(onDemandCount > 0, "Expected on-demand workouts to be re-seeded when DB is empty despite version match")
    }

    @Test("OnDemandWorkoutSeeder: Seed count matches template count")
    @MainActor
    func testWorkoutSeederTemplateCount() throws {
        let expectedCount = OnDemandWorkoutSeeder.allTemplates().count

        let container = try makeInMemoryContainer()
        let context = ModelContext(container)

        UserDefaults.standard.removeObject(forKey: "OnDemandWorkoutSeederVersion")
        try OnDemandWorkoutSeeder.seedIfNeeded(context: context)

        let descriptor = FetchDescriptor<SavedWorkout>()
        let all = try context.fetch(descriptor)
        let onDemandCount = all.filter { $0.isOnDemand }.count
        #expect(onDemandCount == expectedCount, "Seeded count (\(onDemandCount)) should match template count (\(expectedCount))")
    }
}
