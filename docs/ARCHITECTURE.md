# IronForge Architecture

## Overview

IronForge is a modern iOS strength training application with a cloud backend. The app generates intelligent workout plans, tracks training sessions, monitors muscle recovery, and provides comprehensive analytics. It integrates with Apple Health, Apple Watch, and offers widgets and Live Activities for an immersive training experience.

**Technology Stack Summary:**
- **iOS**: SwiftUI, SwiftData, iOS 18+, watchOS 11+
- **Backend**: Node.js 20+, Fastify, TypeScript, Prisma, PostgreSQL
- **Deployment**: Replit (Autoscale for API, Scheduled for jobs)

---

## iOS Architecture

### Platform Requirements
- **Minimum Version**: iOS 18.0+, watchOS 11.0+
- **UI Framework**: SwiftUI (100% declarative UI)
- **Architecture Pattern**: MVVM (Model-View-ViewModel)
- **Concurrency**: Structured concurrency with async/await
- **Persistence**: SwiftData (primary data layer)
- **Dependency Injection**: Protocol-based container (no third-party frameworks)
- **Networking**: Modern async/await URLSession-based client
- **Navigation**: NavigationStack with type-safe route enums
- **State Management**: @Observable classes as ViewModels, Environment for shared state

### Module Structure

```
ios/IronForge/
├── App/
│   ├── IronForgeApp.swift              # App entry point, scene configuration
│   ├── DependencyContainer.swift       # Protocol-based DI container
│   ├── MainTabView.swift               # Root tab navigation
│   └── AppConfiguration.swift          # Environment setup, feature flags
│
├── Core/
│   ├── Models/
│   │   ├── TrainingPlan.swift          # User's active training plan
│   │   ├── EquipmentProfile.swift      # Available equipment configuration
│   │   ├── Exercise.swift              # Exercise reference database
│   │   ├── MuscleGroup.swift           # Muscle group enum and relationships
│   │   ├── WorkoutSession.swift        # Completed workout sessions
│   │   ├── ExerciseLog.swift           # Exercise within a session
│   │   ├── SetLog.swift                # Individual set data (reps, weight, RPE)
│   │   ├── RecoveryState.swift         # Per-muscle recovery tracking
│   │   ├── SavedWorkout.swift          # User-created workout templates
│   │   ├── Milestone.swift             # Achievement tracking
│   │   └── UserPreferences.swift       # App-wide user settings
│   │
│   ├── Persistence/
│   │   ├── ModelContainer+Config.swift # SwiftData container configuration
│   │   ├── ModelMigrations.swift       # Schema migration logic
│   │   └── DataSeeder.swift            # Initial exercise database seed
│   │
│   ├── Networking/
│   │   ├── APIClient.swift             # Base HTTP client protocol + impl
│   │   ├── APIEndpoint.swift           # Endpoint definitions
│   │   ├── APIError.swift              # Network error types
│   │   ├── DTOs/
│   │   │   ├── SharedWorkoutDTO.swift  # Share link payloads
│   │   │   ├── ReportDTO.swift         # Report subscription models
│   │   │   └── HealthCheckDTO.swift    # Backend health status
│   │   └── RequestBuilders/
│   │       ├── ShareLinkRequest.swift
│   │       └── ReportRequest.swift
│   │
│   ├── Extensions/
│   │   ├── Date+Extensions.swift       # Date formatting, calculations
│   │   ├── Double+Extensions.swift     # Weight conversions, rounding
│   │   ├── Color+Extensions.swift      # Theme color extensions
│   │   └── View+Extensions.swift       # Common view modifiers
│   │
│   └── Utilities/
│       ├── Constants.swift             # App-wide constants
│       ├── Formatters.swift            # Number, date, weight formatters
│       ├── Logger.swift                # Structured logging utility
│       └── UserDefaultsKeys.swift      # Keys for UserDefaults storage
│
├── Features/
│   ├── Onboarding/
│   │   ├── OnboardingCoordinator.swift     # Multi-step flow coordinator
│   │   ├── Views/
│   │   │   ├── WelcomeView.swift
│   │   │   ├── PlanSetupView.swift         # Experience, goals, schedule
│   │   │   ├── EquipmentSelectionView.swift
│   │   │   └── PermissionsView.swift       # HealthKit authorization
│   │   └── ViewModels/
│   │       └── OnboardingViewModel.swift
│   │
│   ├── Workout/
│   │   ├── Generation/
│   │   │   ├── WorkoutGenerator.swift      # Core generation engine
│   │   │   ├── ExerciseSelector.swift      # Smart exercise selection
│   │   │   ├── VolumeCalculator.swift      # Sets/reps calculation
│   │   │   └── ProgressionEngine.swift     # Progressive overload logic
│   │   │
│   │   ├── Execution/
│   │   │   ├── Views/
│   │   │   │   ├── WorkoutSessionView.swift    # Active workout UI
│   │   │   │   ├── ExerciseDetailView.swift    # Per-exercise tracking
│   │   │   │   ├── SetInputView.swift          # Set logging interface
│   │   │   │   ├── TimerView.swift             # Rest timer
│   │   │   │   └── WorkoutCompleteView.swift   # Session summary
│   │   │   └── ViewModels/
│   │   │       └── WorkoutSessionViewModel.swift
│   │   │
│   │   ├── PlateCalc/
│   │   │   ├── PlateCalculator.swift          # Plate math algorithm
│   │   │   ├── PlateConfiguration.swift       # Available plates config
│   │   │   └── Views/
│   │   │       └── PlateCalculatorView.swift
│   │   │
│   │   └── Swap/
│   │       ├── ExerciseSwapEngine.swift       # Alternative exercise logic
│   │       ├── Views/
│   │       │   ├── SwapExerciseSheet.swift
│   │       │   └── WorkoutModsPanel.swift     # Mid-workout adjustments
│   │       └── ViewModels/
│   │           └── SwapViewModel.swift
│   │
│   ├── Recovery/
│   │   ├── RecoveryCalculator.swift           # Recovery state algorithm
│   │   ├── MuscleRecoveryModel.swift          # Per-muscle recovery data
│   │   └── Views/
│   │       ├── RecoveryHeatmapView.swift      # Visual muscle map
│   │       └── RecoveryDetailView.swift       # Per-muscle breakdown
│   │
│   ├── Log/
│   │   ├── Views/
│   │   │   ├── WorkoutHistoryView.swift       # Session list
│   │   │   ├── SessionDetailView.swift        # Individual session recap
│   │   │   ├── StreaksView.swift              # Training streaks
│   │   │   ├── MilestonesView.swift           # Achievement gallery
│   │   │   └── ReportsView.swift              # Weekly/monthly reports
│   │   └── ViewModels/
│   │       ├── HistoryViewModel.swift
│   │       └── MilestoneViewModel.swift
│   │
│   ├── Results/
│   │   ├── AnalyticsEngine.swift              # Strength trend calculations
│   │   ├── Views/
│   │   │   ├── StrengthTrendsView.swift       # Line charts, PR tracking
│   │   │   ├── VolumeAnalyticsView.swift      # Weekly volume trends
│   │   │   └── ExerciseComparisonView.swift   # Multi-exercise comparison
│   │   └── ViewModels/
│   │       └── ResultsViewModel.swift
│   │
│   ├── Plan/
│   │   ├── Views/
│   │   │   ├── MyPlanView.swift               # Current plan overview
│   │   │   ├── EditPlanView.swift             # Modify training parameters
│   │   │   └── EquipmentProfileView.swift     # Manage equipment
│   │   └── ViewModels/
│   │       └── PlanViewModel.swift
│   │
│   ├── SavedWorkouts/
│   │   ├── Views/
│   │   │   ├── SavedWorkoutsListView.swift    # Template library
│   │   │   ├── CreateWorkoutView.swift        # Build custom workout
│   │   │   ├── EditWorkoutView.swift          # Modify template
│   │   │   └── ImportWorkoutView.swift        # From share link
│   │   └── ViewModels/
│   │       └── SavedWorkoutsViewModel.swift
│   │
│   └── Settings/
│       ├── Views/
│       │   ├── SettingsView.swift             # Main settings menu
│       │   ├── ProfileView.swift              # User profile
│       │   ├── HealthKitSettingsView.swift    # HealthKit preferences
│       │   ├── NotificationSettingsView.swift
│       │   ├── SubscriptionView.swift         # Premium features
│       │   └── AboutView.swift                # App info, credits
│       └── ViewModels/
│           └── SettingsViewModel.swift
│
├── Integrations/
│   ├── HealthKit/
│   │   ├── HealthKitManager.swift             # HK read/write operations
│   │   ├── HealthKitMocks.swift               # Testing layer
│   │   └── Models/
│   │       └── WorkoutActivityType.swift      # HK workout type mapping
│   │
│   ├── Watch/
│   │   ├── WatchConnectivityManager.swift     # WatchConnectivity session
│   │   ├── WatchMessageHandler.swift          # Message protocol
│   │   └── Models/
│   │       └── WatchWorkoutState.swift        # Shared workout state
│   │
│   ├── Widgets/
│   │   ├── WorkoutWidget.swift                # Today's workout widget
│   │   ├── RecoveryWidget.swift               # Recovery status widget
│   │   ├── StreakWidget.swift                 # Training streak widget
│   │   └── TimelineProviders/
│   │       ├── WorkoutTimelineProvider.swift
│   │       └── RecoveryTimelineProvider.swift
│   │
│   └── LiveActivity/
│       ├── WorkoutLiveActivity.swift          # Live Activity definition
│       ├── WorkoutActivityAttributes.swift    # Activity state model
│       └── ActivityManager.swift              # Start/update/end logic
│
├── DesignSystem/
│   ├── Theme.swift                            # Color scheme, typography
│   ├── Components/
│   │   ├── Buttons/
│   │   │   ├── PrimaryButton.swift
│   │   │   ├── SecondaryButton.swift
│   │   │   └── IconButton.swift
│   │   ├── Cards/
│   │   │   ├── WorkoutCard.swift
│   │   │   ├── ExerciseCard.swift
│   │   │   └── StatCard.swift
│   │   ├── Badges/
│   │   │   ├── PRBadge.swift
│   │   │   └── MilestoneBadge.swift
│   │   ├── Charts/
│   │   │   ├── StrengthLineChart.swift
│   │   │   ├── VolumeBarChart.swift
│   │   │   └── RecoveryGaugeChart.swift
│   │   ├── Forms/
│   │   │   ├── LabeledTextField.swift
│   │   │   ├── PickerField.swift
│   │   │   └── ToggleRow.swift
│   │   └── Loading/
│   │       ├── LoadingView.swift
│   │       └── ErrorView.swift
│   │
│   ├── Icons/
│   │   ├── SFSymbolsMapping.swift             # Centralized SF Symbols
│   │   └── CustomIcons.swift                  # Custom icon assets
│   │
│   └── Modifiers/
│       ├── CardModifier.swift
│       ├── LoadingModifier.swift
│       └── ShakeModifier.swift
│
└── Resources/
    ├── Assets.xcassets/
    │   ├── AppIcon.appiconset
    │   ├── Colors/
    │   └── Images/
    └── Localizable.strings                    # Localization strings
```

### Data Flow Architecture

```
┌─────────────┐
│    View     │  SwiftUI View (declarative UI)
└──────┬──────┘
       │ User Action (e.g., tap "Start Workout")
       ↓
┌─────────────┐
│ ViewModel   │  @Observable class, manages UI state
└──────┬──────┘
       │ Business Logic (e.g., generateWorkout())
       ↓
┌─────────────┐
│   Service   │  WorkoutGenerator, RecoveryCalculator, etc.
│   /Engine   │  (Injected via DI container)
└──────┬──────┘
       │ Data Operations (CRUD)
       ↓
┌─────────────┐
│  SwiftData  │  ModelContext, ModelContainer
│   Layer     │  (Persistent storage)
└──────┬──────┘
       │ Data Change Notification
       ↓
┌─────────────┐
│ ViewModel   │  State updates via @Observable
└──────┬──────┘
       │ State binding
       ↓
┌─────────────┐
│    View     │  UI automatically re-renders
└─────────────┘
```

**Example Flow: Starting a Workout**

1. User taps "Start Workout" in `WorkoutSessionView`
2. `WorkoutSessionViewModel.startWorkout()` is called
3. ViewModel uses injected `WorkoutGenerator` protocol
4. `WorkoutGenerator` queries SwiftData for:
   - Current `TrainingPlan`
   - Recent `WorkoutSession` history
   - `RecoveryState` for each muscle group
   - Available `EquipmentProfile`
5. Generator runs algorithm to select exercises, calculate volume
6. New `WorkoutSession` is inserted into SwiftData ModelContext
7. ViewModel updates `@Published` state (`currentWorkout`)
8. View automatically re-renders with new workout

### Key Protocols

#### Dependency Injection Container

```swift
// Core protocol for dependency resolution
protocol DependencyContainer {
    func resolve<T>(_ type: T.Type) -> T
}

// App-wide container
final class AppDependencyContainer: DependencyContainer {
    private let modelContainer: ModelContainer
    private let apiClient: APIClient

    // Lazy singletons
    private lazy var workoutGenerator: WorkoutGenerating = WorkoutGenerator(
        modelContext: modelContainer.mainContext,
        recoveryCalculator: recoveryCalculator
    )

    private lazy var recoveryCalculator: RecoveryCalculating = RecoveryCalculator()

    private lazy var healthKitManager: HealthKitManaging = HealthKitManager()

    func resolve<T>(_ type: T.Type) -> T {
        switch type {
        case is WorkoutGenerating.Type:
            return workoutGenerator as! T
        case is RecoveryCalculating.Type:
            return recoveryCalculator as! T
        case is HealthKitManaging.Type:
            return healthKitManager as! T
        case is APIClient.Type:
            return apiClient as! T
        default:
            fatalError("No registration for type \(type)")
        }
    }
}
```

#### Core Service Protocols

```swift
// Workout Generation
protocol WorkoutGenerating {
    func generateWorkout(for plan: TrainingPlan) async throws -> WorkoutSession
    func selectExercises(
        targetMuscles: [MuscleGroup],
        equipment: EquipmentProfile,
        recoveryState: [MuscleGroup: Double]
    ) -> [Exercise]
    func calculateVolume(
        exercise: Exercise,
        experience: ExperienceLevel,
        goal: TrainingGoal
    ) -> (sets: Int, reps: ClosedRange<Int>)
}

// Recovery Calculation
protocol RecoveryCalculating {
    func calculateRecoveryState(
        for muscleGroup: MuscleGroup,
        lastWorkout: WorkoutSession?
    ) -> Double // 0.0 (fully recovered) to 1.0 (fully fatigued)

    func updateRecovery(
        after workout: WorkoutSession,
        modelContext: ModelContext
    ) async throws

    func getRecoveryMap() async -> [MuscleGroup: Double]
}

// HealthKit Integration
protocol HealthKitManaging {
    var isAuthorized: Bool { get }

    func requestAuthorization() async throws
    func saveWorkout(_ session: WorkoutSession) async throws
    func fetchHeartRateData(for session: WorkoutSession) async throws -> [Double]
    func fetchActiveEnergyBurned(for date: Date) async throws -> Double
}

// API Client
protocol APIClient {
    func request<T: Decodable>(
        _ endpoint: APIEndpoint,
        method: HTTPMethod,
        body: Encodable?
    ) async throws -> T

    func createShareLink(workout: SavedWorkout) async throws -> String
    func fetchSharedWorkout(linkId: String) async throws -> SharedWorkoutDTO
    func subscribeToReport(preferences: ReportPreference) async throws
}

// Exercise Swap Logic
protocol ExerciseSwapping {
    func findAlternatives(
        for exercise: Exercise,
        equipment: EquipmentProfile,
        recoveryState: [MuscleGroup: Double]
    ) -> [Exercise]

    func swapExercise(
        in workout: WorkoutSession,
        old: Exercise,
        new: Exercise
    ) async throws
}

// Plate Calculation
protocol PlateCalculating {
    func calculatePlates(
        targetWeight: Double,
        barWeight: Double,
        availablePlates: [Double]
    ) -> [Double: Int]? // [plateWeight: count] or nil if impossible
}
```

### SwiftData Models (Schema Overview)

#### Training Plan & Configuration

```swift
@Model
final class TrainingPlan {
    var id: UUID
    var createdAt: Date
    var experienceLevel: ExperienceLevel // beginner, intermediate, advanced
    var primaryGoal: TrainingGoal // strength, hypertrophy, endurance
    var daysPerWeek: Int
    var sessionDuration: Int // minutes
    var equipment: EquipmentProfile?

    // Relationships
    @Relationship(deleteRule: .cascade)
    var workoutSessions: [WorkoutSession]
}

@Model
final class EquipmentProfile {
    var id: UUID
    var name: String
    var hasBarbell: Bool
    var hasDumbbells: Bool
    var hasCables: Bool
    var hasMachines: Bool
    var availablePlates: [Double] // [45, 35, 25, 10, 5, 2.5]
    var dumbellRange: ClosedRange<Double>? // 5...100 lbs
}

@Model
final class Exercise {
    var id: UUID
    var name: String
    var primaryMuscles: [MuscleGroup]
    var secondaryMuscles: [MuscleGroup]
    var equipment: EquipmentType
    var difficulty: ExerciseLevel
    var isCompound: Bool
    var videoURL: String?
    var instructions: [String]
}
```

#### Workout Sessions

```swift
@Model
final class WorkoutSession {
    var id: UUID
    var startTime: Date
    var endTime: Date?
    var isCompleted: Bool
    var notes: String?
    var source: WorkoutSource // generated, saved, custom

    // Relationships
    @Relationship(deleteRule: .cascade)
    var exercises: [ExerciseLog]

    @Relationship(inverse: \TrainingPlan.workoutSessions)
    var plan: TrainingPlan?

    // Computed
    var duration: TimeInterval? {
        guard let end = endTime else { return nil }
        return end.timeIntervalSince(startTime)
    }

    var totalVolume: Double {
        exercises.reduce(0) { $0 + $1.totalVolume }
    }
}

@Model
final class ExerciseLog {
    var id: UUID
    var order: Int
    var exercise: Exercise?
    var notes: String?

    @Relationship(deleteRule: .cascade)
    var sets: [SetLog]

    @Relationship(inverse: \WorkoutSession.exercises)
    var session: WorkoutSession?

    var totalVolume: Double {
        sets.reduce(0) { $0 + ($1.weight * Double($1.reps)) }
    }
}

@Model
final class SetLog {
    var id: UUID
    var setNumber: Int
    var reps: Int
    var weight: Double
    var rpe: Double? // Rate of Perceived Exertion (1-10)
    var isWarmup: Bool
    var completedAt: Date

    @Relationship(inverse: \ExerciseLog.sets)
    var exerciseLog: ExerciseLog?
}
```

#### Recovery & Progress

```swift
@Model
final class RecoveryState {
    var id: UUID
    var muscleGroup: MuscleGroup
    var fatigueLevel: Double // 0.0 to 1.0
    var lastWorked: Date
    var updatedAt: Date
}

@Model
final class Milestone {
    var id: UUID
    var type: MilestoneType // PR, streak, volume, consistency
    var title: String
    var description: String
    var achievedAt: Date
    var metadata: [String: String]? // e.g., ["exercise": "Squat", "weight": "315"]
}
```

#### Saved Workouts

```swift
@Model
final class SavedWorkout {
    var id: UUID
    var name: String
    var description: String?
    var createdAt: Date
    var isPublic: Bool
    var exercises: [SavedExercise] // Codable struct
    var estimatedDuration: Int // minutes
}

struct SavedExercise: Codable {
    var exerciseId: UUID
    var sets: Int
    var repsRange: ClosedRange<Int>
    var notes: String?
}
```

#### User Preferences

```swift
@Model
final class UserPreferences {
    var id: UUID
    var weightUnit: WeightUnit // lbs, kg
    var distanceUnit: DistanceUnit
    var restTimerDuration: Int // seconds
    var enableRestTimerSound: Bool
    var enableHaptics: Bool
    var syncWithHealthKit: Bool
    var themePreference: ThemeMode // light, dark, system
}
```

### Dependency Injection Pattern

The app uses a protocol-based dependency injection container without third-party frameworks. This approach provides:
- Clear dependency boundaries
- Easy unit testing with mocks
- Type-safe resolution
- Lazy initialization for performance

**Environment Injection Example:**

```swift
@main
struct IronForgeApp: App {
    let container = AppDependencyContainer()
    let modelContainer: ModelContainer

    init() {
        do {
            modelContainer = try ModelContainer(
                for: TrainingPlan.self,
                WorkoutSession.self,
                Exercise.self
                // ... all models
            )
            container.setModelContainer(modelContainer)
        } catch {
            fatalError("Failed to initialize ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environment(\.dependencyContainer, container)
                .modelContainer(modelContainer)
        }
    }
}

// Environment key
private struct DependencyContainerKey: EnvironmentKey {
    static let defaultValue: DependencyContainer? = nil
}

extension EnvironmentValues {
    var dependencyContainer: DependencyContainer? {
        get { self[DependencyContainerKey.self] }
        set { self[DependencyContainerKey.self] = newValue }
    }
}

// ViewModel usage
@Observable
final class WorkoutSessionViewModel {
    @ObservationIgnored
    private let workoutGenerator: WorkoutGenerating

    @ObservationIgnored
    private let recoveryCalculator: RecoveryCalculating

    init(container: DependencyContainer) {
        self.workoutGenerator = container.resolve(WorkoutGenerating.self)
        self.recoveryCalculator = container.resolve(RecoveryCalculating.self)
    }
}
```

### Navigation Pattern

Type-safe navigation using `NavigationStack` with route enums:

```swift
enum WorkoutRoute: Hashable {
    case generation
    case session(WorkoutSession)
    case exerciseDetail(ExerciseLog)
    case plateCalculator(targetWeight: Double)
    case swapExercise(current: Exercise)
}

struct WorkoutCoordinatorView: View {
    @State private var navigationPath = NavigationPath()

    var body: some View {
        NavigationStack(path: $navigationPath) {
            WorkoutHomeView()
                .navigationDestination(for: WorkoutRoute.self) { route in
                    switch route {
                    case .generation:
                        WorkoutGenerationView()
                    case .session(let workout):
                        WorkoutSessionView(workout: workout)
                    case .exerciseDetail(let exercise):
                        ExerciseDetailView(exercise: exercise)
                    case .plateCalculator(let weight):
                        PlateCalculatorView(targetWeight: weight)
                    case .swapExercise(let exercise):
                        SwapExerciseSheet(current: exercise)
                    }
                }
        }
    }
}
```

---

## Backend Architecture

### Technology Stack

- **Runtime**: Node.js 20+ (LTS)
- **Framework**: Fastify (high-performance HTTP framework)
- **Language**: TypeScript (strict mode)
- **ORM**: Prisma (type-safe database client)
- **Database**: PostgreSQL 15+
- **Validation**: Zod (runtime schema validation)
- **Authentication**: JWT tokens (Apple Sign In integration)
- **Rate Limiting**: @fastify/rate-limit
- **CORS**: @fastify/cors
- **Deployment**: Replit (Autoscale for API, Scheduled for cron jobs)

### Project Structure

```
backend/
├── src/
│   ├── server.ts                       # Fastify app setup, plugin registration
│   ├── config/
│   │   ├── environment.ts              # Environment variable validation
│   │   ├── database.ts                 # Prisma client singleton
│   │   └── logger.ts                   # Pino logger configuration
│   │
│   ├── routes/
│   │   ├── shareLinks.ts               # POST /share, GET /share/:linkId
│   │   ├── reports.ts                  # POST /reports/subscribe, GET /reports/preferences
│   │   └── health.ts                   # GET /health, GET /health/db
│   │
│   ├── services/
│   │   ├── shareLinkService.ts         # Share link business logic
│   │   ├── reportService.ts            # Report generation and delivery
│   │   └── emailService.ts             # Email delivery (future: Resend/SendGrid)
│   │
│   ├── jobs/
│   │   ├── weeklyReport.ts             # Cron job for weekly report generation
│   │   └── cleanupExpiredLinks.ts      # Remove expired share links
│   │
│   ├── middleware/
│   │   ├── auth.ts                     # JWT validation middleware
│   │   ├── errorHandler.ts             # Global error handling
│   │   └── requestLogger.ts            # HTTP request logging
│   │
│   ├── schemas/
│   │   ├── shareLinkSchemas.ts         # Zod schemas for share link payloads
│   │   ├── reportSchemas.ts            # Zod schemas for report requests
│   │   └── errorSchemas.ts             # Standard error response schemas
│   │
│   ├── types/
│   │   ├── fastify.d.ts                # Fastify type augmentation
│   │   ├── jwt.d.ts                    # JWT payload types
│   │   └── errors.ts                   # Custom error classes
│   │
│   └── utils/
│       ├── linkGenerator.ts            # Unique link ID generation
│       ├── crypto.ts                   # Encryption/decryption utilities
│       └── dateHelpers.ts              # Date manipulation helpers
│
├── prisma/
│   ├── schema.prisma                   # Database schema definition
│   ├── migrations/                     # Migration history
│   └── seed.ts                         # Initial data seeding
│
├── tests/
│   ├── unit/
│   │   ├── services/
│   │   └── utils/
│   ├── integration/
│   │   ├── routes/
│   │   └── jobs/
│   └── setup.ts                        # Test environment setup
│
├── scripts/
│   ├── migrate.sh                      # Run Prisma migrations
│   └── seed.sh                         # Seed database
│
├── .replit                             # Replit deployment config
├── replit.nix                          # Nix environment for Replit
├── package.json
├── tsconfig.json
├── .env.example
└── README.md
```

### Database Schema (Prisma)

```prisma
// prisma/schema.prisma

generator client {
  provider = "prisma-client-js"
}

datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}

model User {
  id            String   @id @default(cuid())
  deviceId      String?  @unique // For anonymous users
  appleId       String?  @unique // Apple Sign In sub
  email         String?
  createdAt     DateTime @default(now())
  updatedAt     DateTime @updatedAt

  sharedWorkouts SharedWorkout[]
  reportPreferences ReportPreference?

  @@index([deviceId])
  @@index([appleId])
}

model SharedWorkout {
  id            String   @id @default(cuid())
  linkId        String   @unique // Public short link ID (e.g., "x7k2m9p")
  userId        String
  user          User     @relation(fields: [userId], references: [id], onDelete: Cascade)

  workoutData   Json     // Serialized SavedWorkout payload
  title         String
  description   String?

  createdAt     DateTime @default(now())
  expiresAt     DateTime // Default: 30 days from creation
  accessCount   Int      @default(0)

  @@index([linkId])
  @@index([userId])
  @@index([expiresAt])
}

model ReportPreference {
  id            String   @id @default(cuid())
  userId        String   @unique
  user          User     @relation(fields: [userId], references: [id], onDelete: Cascade)

  frequency     ReportFrequency // WEEKLY, MONTHLY
  email         String?
  isEnabled     Boolean  @default(true)

  createdAt     DateTime @default(now())
  updatedAt     DateTime @updatedAt
  lastSentAt    DateTime?

  @@index([userId])
}

enum ReportFrequency {
  WEEKLY
  MONTHLY
}

model CronLog {
  id            String   @id @default(cuid())
  jobName       String
  status        JobStatus
  startedAt     DateTime @default(now())
  completedAt   DateTime?
  error         String?
  recordsProcessed Int   @default(0)

  @@index([jobName, startedAt])
}

enum JobStatus {
  RUNNING
  SUCCESS
  FAILED
}
```

### API Architecture

#### Server Setup (Fastify)

```typescript
// src/server.ts
import Fastify from 'fastify';
import fastifyCors from '@fastify/cors';
import fastifyRateLimit from '@fastify/rate-limit';
import { PrismaClient } from '@prisma/client';

// Routes
import shareLinkRoutes from './routes/shareLinks';
import reportRoutes from './routes/reports';
import healthRoutes from './routes/health';

// Middleware
import { authMiddleware } from './middleware/auth';
import { errorHandler } from './middleware/errorHandler';
import { requestLogger } from './middleware/requestLogger';

// Config
import { config } from './config/environment';
import { logger } from './config/logger';

const prisma = new PrismaClient();

const server = Fastify({
  logger: logger,
  trustProxy: true,
});

// Plugins
await server.register(fastifyCors, {
  origin: config.ALLOWED_ORIGINS, // iOS app bundle ID
  credentials: true,
});

await server.register(fastifyRateLimit, {
  max: 100, // 100 requests
  timeWindow: '15 minutes',
});

// Hooks
server.addHook('onRequest', requestLogger);
server.addHook('preHandler', authMiddleware);
server.setErrorHandler(errorHandler);

// Routes
await server.register(shareLinkRoutes, { prefix: '/api/v1/share' });
await server.register(reportRoutes, { prefix: '/api/v1/reports' });
await server.register(healthRoutes, { prefix: '/health' });

// Graceful shutdown
const shutdown = async () => {
  await server.close();
  await prisma.$disconnect();
  process.exit(0);
};

process.on('SIGINT', shutdown);
process.on('SIGTERM', shutdown);

// Start server
const start = async () => {
  try {
    await server.listen({
      port: config.PORT,
      host: '0.0.0.0',
    });
    logger.info(`Server listening on port ${config.PORT}`);
  } catch (err) {
    logger.error(err);
    process.exit(1);
  }
};

start();
```

#### Service Layer Example

```typescript
// src/services/shareLinkService.ts
import { PrismaClient, SharedWorkout } from '@prisma/client';
import { generateLinkId } from '../utils/linkGenerator';
import { AppError } from '../types/errors';

const prisma = new PrismaClient();

export class ShareLinkService {
  async createShareLink(
    userId: string,
    workoutData: object,
    title: string,
    description?: string,
  ): Promise<SharedWorkout> {
    const linkId = generateLinkId(); // e.g., "x7k2m9p"
    const expiresAt = new Date();
    expiresAt.setDate(expiresAt.getDate() + 30); // 30 days

    const sharedWorkout = await prisma.sharedWorkout.create({
      data: {
        linkId,
        userId,
        workoutData,
        title,
        description,
        expiresAt,
      },
    });

    return sharedWorkout;
  }

  async getSharedWorkout(linkId: string): Promise<SharedWorkout> {
    const workout = await prisma.sharedWorkout.findUnique({
      where: { linkId },
    });

    if (!workout) {
      throw new AppError('Share link not found', 404);
    }

    if (workout.expiresAt < new Date()) {
      throw new AppError('Share link has expired', 410);
    }

    // Increment access count
    await prisma.sharedWorkout.update({
      where: { id: workout.id },
      data: { accessCount: { increment: 1 } },
    });

    return workout;
  }

  async deleteShareLink(linkId: string, userId: string): Promise<void> {
    const workout = await prisma.sharedWorkout.findUnique({
      where: { linkId },
    });

    if (!workout) {
      throw new AppError('Share link not found', 404);
    }

    if (workout.userId !== userId) {
      throw new AppError('Unauthorized', 403);
    }

    await prisma.sharedWorkout.delete({
      where: { id: workout.id },
    });
  }
}
```

### API Endpoints Summary

For full API specification, see [docs/API.md](/Users/leonardoteixeira/Aleo-FitB/docs/API.md).

#### Share Links

- `POST /api/v1/share` - Create a new share link
- `GET /api/v1/share/:linkId` - Retrieve shared workout by link ID
- `DELETE /api/v1/share/:linkId` - Delete a share link (owner only)

#### Reports

- `POST /api/v1/reports/subscribe` - Subscribe to weekly/monthly reports
- `GET /api/v1/reports/preferences` - Get current report preferences
- `PATCH /api/v1/reports/preferences` - Update report preferences

#### Health Checks

- `GET /health` - Basic health check (returns 200 OK)
- `GET /health/db` - Database connection check

### Background Jobs

#### Weekly Report Generator

```typescript
// src/jobs/weeklyReport.ts
import { PrismaClient } from '@prisma/client';
import { ReportService } from '../services/reportService';

const prisma = new PrismaClient();
const reportService = new ReportService();

export async function runWeeklyReportJob() {
  const logEntry = await prisma.cronLog.create({
    data: {
      jobName: 'weekly-report',
      status: 'RUNNING',
    },
  });

  try {
    const preferences = await prisma.reportPreference.findMany({
      where: {
        frequency: 'WEEKLY',
        isEnabled: true,
      },
      include: { user: true },
    });

    let processed = 0;

    for (const pref of preferences) {
      await reportService.generateAndSendReport(pref.user, 'WEEKLY');

      await prisma.reportPreference.update({
        where: { id: pref.id },
        data: { lastSentAt: new Date() },
      });

      processed++;
    }

    await prisma.cronLog.update({
      where: { id: logEntry.id },
      data: {
        status: 'SUCCESS',
        completedAt: new Date(),
        recordsProcessed: processed,
      },
    });
  } catch (error) {
    await prisma.cronLog.update({
      where: { id: logEntry.id },
      data: {
        status: 'FAILED',
        completedAt: new Date(),
        error: error.message,
      },
    });
    throw error;
  }
}
```

**Replit Scheduled Deployment:**

```yaml
# .replit
run = "npm run dev"

[deployment]
run = ["sh", "-c", "npm run start"]

[[ports]]
localPort = 3000
externalPort = 80

# Scheduled job for weekly reports (every Monday at 9am UTC)
[scheduled_jobs]
[[scheduled_jobs.job]]
name = "weekly-report"
schedule = "0 9 * * 1"
run = ["node", "dist/jobs/weeklyReport.js"]
```

### Security

#### Authentication

- **JWT Tokens**: iOS app sends JWT in `Authorization: Bearer <token>` header
- **Apple Sign In**: Backend verifies Apple ID tokens against Apple's public keys
- **Anonymous Users**: Device ID-based authentication for users without Apple ID

#### Input Validation

All request payloads validated with Zod schemas:

```typescript
// src/schemas/shareLinkSchemas.ts
import { z } from 'zod';

export const CreateShareLinkSchema = z.object({
  workoutData: z.object({
    name: z.string().min(1).max(100),
    exercises: z.array(z.object({
      exerciseId: z.string().uuid(),
      sets: z.number().int().min(1).max(10),
      reps: z.string(), // e.g., "8-12"
    })),
  }),
  title: z.string().min(1).max(100),
  description: z.string().max(500).optional(),
});

export type CreateShareLinkBody = z.infer<typeof CreateShareLinkSchema>;
```

#### Rate Limiting

- **Global**: 100 requests per 15 minutes per IP
- **Share Link Creation**: 10 links per hour per user
- **Report Subscription**: 5 requests per hour per user

#### CORS

- **Allowed Origins**: iOS app bundle identifier (`com.ironforge.app`)
- **Allowed Methods**: GET, POST, PATCH, DELETE
- **Credentials**: Enabled for cookie-based sessions (future)

#### Environment Variables

```bash
# .env.example
NODE_ENV=production
PORT=3000

DATABASE_URL=postgresql://user:password@host:5432/ironforge

JWT_SECRET=<256-bit-secret>
JWT_EXPIRATION=7d

APPLE_CLIENT_ID=com.ironforge.app
APPLE_TEAM_ID=<apple-team-id>
APPLE_KEY_ID=<apple-key-id>

ALLOWED_ORIGINS=com.ironforge.app

# Email service (future)
RESEND_API_KEY=<resend-key>
FROM_EMAIL=reports@ironforge.app

# Logging
LOG_LEVEL=info
```

### Deployment (Replit)

#### Autoscale Deployment (API)

- **Type**: Autoscale
- **Entry Point**: `npm run start` (runs `server.ts`)
- **Scaling**: Automatically scales based on traffic
- **Health Check**: `/health` endpoint
- **Environment**: Node.js 20 LTS

#### Scheduled Deployment (Cron Jobs)

- **Type**: Scheduled
- **Jobs**:
  - Weekly Report: Every Monday at 9am UTC (`0 9 * * 1`)
  - Cleanup Expired Links: Daily at 2am UTC (`0 2 * * *`)
- **Execution**: Isolated Node.js processes

#### Database

- **Provider**: Replit PostgreSQL (managed)
- **Connection Pooling**: Prisma connection pool (max 10 connections)
- **Migrations**: Run via `prisma migrate deploy` on deployment

---

## Cross-Platform Integration

### iOS ↔ Backend Communication

#### Share Link Flow

1. User taps "Share Workout" in iOS app
2. iOS serializes `SavedWorkout` to JSON
3. `POST /api/v1/share` with workout payload
4. Backend generates unique `linkId`, stores in PostgreSQL
5. Backend returns URL: `https://ironforge.app/share/{linkId}`
6. iOS presents share sheet with URL
7. Recipient opens URL, iOS app intercepts via Universal Link
8. iOS app calls `GET /api/v1/share/{linkId}`
9. Backend returns workout JSON
10. iOS app imports workout into local SwiftData store

#### Report Subscription Flow

1. User enables "Weekly Report" in iOS Settings
2. iOS calls `POST /api/v1/reports/subscribe` with email + frequency
3. Backend stores preference in `ReportPreference` table
4. Weekly cron job queries users with `frequency: WEEKLY`
5. Backend generates report (calls iOS app to fetch workout data via push notification trigger)
6. Backend emails report to user
7. iOS can query `GET /api/v1/reports/preferences` to show current settings

### Apple Watch Integration

- **WatchConnectivity**: Bidirectional communication between iPhone and Watch
- **Watch App**: Minimal UI for active workout tracking
- **Data Flow**:
  - iPhone sends current `WorkoutSession` to Watch on session start
  - Watch displays exercise, set, timer UI
  - Watch sends completed sets back to iPhone via `WCSession`
  - iPhone persists to SwiftData, syncs to HealthKit

### Widgets

- **Timeline Provider**: Queries SwiftData for today's workout + recovery state
- **Refresh Policy**: `.atEnd` (updates when widget displayed)
- **Deep Links**: Tapping widget opens directly to `WorkoutSessionView`

### Live Activities

- **Trigger**: Started when user begins workout session
- **Content**: Current exercise, set number, rest timer
- **Updates**: Pushed via ActivityKit when set completed
- **Dismissal**: Automatic when workout marked complete

---

## Testing Strategy

### iOS Testing

#### Unit Tests
- ViewModels (business logic, state management)
- Services (WorkoutGenerator, RecoveryCalculator)
- Utilities (formatters, extensions)

#### Integration Tests
- SwiftData CRUD operations
- API client request/response handling
- HealthKit read/write operations

#### UI Tests
- Critical user flows (onboarding, workout session, set logging)
- Navigation paths
- Error states

#### Mock Strategy
```swift
final class MockWorkoutGenerator: WorkoutGenerating {
    var generateWorkoutCalled = false
    var generateWorkoutResult: WorkoutSession?

    func generateWorkout(for plan: TrainingPlan) async throws -> WorkoutSession {
        generateWorkoutCalled = true
        if let result = generateWorkoutResult {
            return result
        }
        throw TestError.notConfigured
    }
}
```

### Backend Testing

#### Unit Tests
- Service layer logic (shareLinkService, reportService)
- Utility functions (linkGenerator, crypto)
- Schema validation (Zod schemas)

#### Integration Tests
- API endpoint responses
- Database operations via Prisma
- Authentication middleware

#### E2E Tests
- Full request/response cycles
- Cron job execution
- Error handling

#### Test Database
```typescript
// tests/setup.ts
import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient({
  datasources: {
    db: {
      url: process.env.TEST_DATABASE_URL,
    },
  },
});

beforeEach(async () => {
  await prisma.$executeRaw`TRUNCATE TABLE "User", "SharedWorkout" CASCADE`;
});
```

---

## Performance Considerations

### iOS

- **SwiftData Indexing**: Index frequently queried fields (`WorkoutSession.startTime`, `Exercise.primaryMuscles`)
- **Lazy Loading**: Use `@Relationship` with `.nullify` delete rules to avoid loading entire object graphs
- **Background Contexts**: Run workout generation on background `ModelContext`
- **Image Caching**: Cache exercise images/videos using `NSCache`
- **HealthKit Batching**: Batch-read heart rate samples instead of individual queries

### Backend

- **Database Indexes**: Index `linkId`, `userId`, `expiresAt` on `SharedWorkout`
- **Connection Pooling**: Prisma pool size 10 connections
- **Query Optimization**: Use Prisma's `select` to fetch only required fields
- **Caching**: Consider Redis for frequently accessed share links (future)
- **Pagination**: Limit query results to 50 records per page

---

## Future Architecture Enhancements

### iOS

- **Offline-First Sync**: Queue API requests when offline, sync when online
- **CloudKit Sync**: Optionally sync SwiftData to iCloud for multi-device support
- **Modular Package Structure**: Swift Package for Core, Features as separate targets
- **Snapshot Testing**: Add snapshot tests for complex UI components
- **AI Exercise Form Analysis**: Use CoreML + Vision for form check via camera

### Backend

- **GraphQL API**: Migrate from REST to GraphQL for flexible querying
- **WebSocket Support**: Real-time workout session sync between devices
- **Redis Caching**: Cache share links, user preferences
- **CDN for Media**: Serve exercise videos via CDN (Cloudflare)
- **Multi-Region Deployment**: Deploy API to multiple regions for lower latency

---

## Conclusion

IronForge's architecture is designed for scalability, maintainability, and performance. The iOS app leverages modern SwiftUI and SwiftData for a reactive, declarative codebase, while the backend uses TypeScript and Fastify for type-safe, high-performance API services.

Key architectural principles:
- **Separation of Concerns**: Clear boundaries between UI, business logic, and data layers
- **Protocol-Oriented Design**: Dependency injection via protocols for testability
- **Type Safety**: SwiftData models + Prisma schema ensure compile-time safety
- **Modern Concurrency**: async/await throughout iOS and backend
- **Scalable Backend**: Fastify + Prisma + PostgreSQL can handle thousands of concurrent users

For additional documentation, see:
- [docs/API.md](/Users/leonardoteixeira/Aleo-FitB/docs/API.md) - Full API specification
- [docs/CONTRIBUTING.md](/Users/leonardoteixeira/Aleo-FitB/docs/CONTRIBUTING.md) - Development guide
- [docs/DEPLOYMENT.md](/Users/leonardoteixeira/Aleo-FitB/docs/DEPLOYMENT.md) - Deployment instructions
