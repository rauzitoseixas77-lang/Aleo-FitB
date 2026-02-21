import SwiftUI
import SwiftData

// MARK: - Service Protocols

@MainActor
protocol WorkoutGenerating: Sendable {
    func generate(plan: TrainingPlan, equipment: EquipmentProfile, recovery: [RecoveryState], history: [WorkoutSession], preferences: UserPreferences, exercises: [Exercise], seed: UInt64?) async -> WorkoutDraft
}

protocol RecoveryCalculating: Sendable {
    func freshness(for muscleGroup: MuscleGroup, state: RecoveryState, at date: Date) -> Double
    /// Apply a training stimulus. `volume` must be in **kg-reps**.
    /// Callers using lb-reps must convert first (multiply by RecoveryCalculator.lbToKg).
    func applyStimulus(to state: RecoveryState, volume: Double, at date: Date) -> RecoveryState
}

protocol PlateCalculating: Sendable {
    func calculate(targetWeight: Double, barWeight: Double, availablePlates: [Double], hasCollars: Bool, collarWeight: Double) -> PlateResult
}

struct WorkoutHealthData: Sendable {
    let id: String
    let name: String
    let startedAt: Date
    let completedAt: Date
    let estimatedCalories: Double
}

protocol HealthKitManaging: Sendable {
    func requestAuthorization() async throws
    func writeWorkout(data: WorkoutHealthData) async throws
    func readBodyWeight() async throws -> Double?
}

// MARK: - Data Types

struct WorkoutDraft: Sendable {
    let name: String
    let exercises: [DraftExercise]
    let targetMuscles: [MuscleGroup]
    let estimatedDurationMinutes: Int

    struct DraftExercise: Sendable {
        let exerciseId: String
        let exerciseName: String
        let primaryMuscles: [MuscleGroup]
        let sets: [DraftSet]
        let restSeconds: Int
        let supersetGroupId: String?
        let notes: String
    }

    struct DraftSet: Sendable {
        let type: SetType
        let targetReps: Int?
        let weight: Double?
        let weightUnit: String
        let durationSeconds: Int?
    }
}

struct PlateResult: Sendable {
    let platesPerSide: [Double]
    let achievedWeight: Double
    let targetWeight: Double
    let isExact: Bool
}

// MARK: - App Container (DI)

@MainActor
@Observable
final class AppContainer {
    let modelContainer: ModelContainer
    let workoutGenerator: any WorkoutGenerating
    let recoveryCalculator: any RecoveryCalculating
    let plateCalculator: any PlateCalculating
    let healthKitManager: any HealthKitManaging
    let healthDataStore: any HealthDataProviding
    let healthKitSyncManager: HealthKitSyncManager
    let botAPIClient: any BotAPIClientProtocol
    let subscriptionManager: SubscriptionManager

    init(
        modelContainer: ModelContainer,
        workoutGenerator: any WorkoutGenerating = WorkoutGenerator(),
        recoveryCalculator: any RecoveryCalculating = RecoveryCalculator(),
        plateCalculator: any PlateCalculating = PlateCalculatorEngine(),
        healthKitManager: any HealthKitManaging = LiveHealthKitManager(),
        healthDataStore: (any HealthDataProviding)? = nil,
        healthKitSyncManager: HealthKitSyncManager? = nil,
        botAPIClient: (any BotAPIClientProtocol)? = nil,
        subscriptionManager: SubscriptionManager = SubscriptionManager()
    ) {
        self.modelContainer = modelContainer
        self.workoutGenerator = workoutGenerator
        self.recoveryCalculator = recoveryCalculator
        self.plateCalculator = plateCalculator
        self.healthKitManager = healthKitManager
        self.healthDataStore = healthDataStore ?? LiveHealthDataStore(modelContainer: modelContainer)
        self.healthKitSyncManager = healthKitSyncManager ?? HealthKitSyncManager(modelContainer: modelContainer)
        self.botAPIClient = botAPIClient ?? LiveBotAPIClient()
        self.subscriptionManager = subscriptionManager
    }
}

// MARK: - Environment Key

struct AppContainerKey: EnvironmentKey {
    static let defaultValue: AppContainer? = nil
}

extension EnvironmentValues {
    var appContainer: AppContainer? {
        get { self[AppContainerKey.self] }
        set { self[AppContainerKey.self] = newValue }
    }
}
