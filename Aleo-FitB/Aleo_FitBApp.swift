import SwiftUI
import SwiftData

@main
struct Aleo_FitBApp: App {
    @State private var appContainer: AppContainer?
    @State private var showOnboarding = false

    var body: some Scene {
        WindowGroup {
            Group {
                if let appContainer {
                    if showOnboarding {
                        OnboardingFlowView(onComplete: {
                            showOnboarding = false
                        })
                        .environment(appContainer)
                        .modelContainer(appContainer.modelContainer)
                    } else {
                        MainTabView()
                            .environment(appContainer)
                            .modelContainer(appContainer.modelContainer)
                    }
                } else {
                    ProgressView("Loading...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(AleoTheme.background)
                }
            }
            .preferredColorScheme(.dark)
            .task {
                await setupApp()
            }
        }
    }

    private func setupApp() async {
        do {
            let container = try PersistenceController.makeContainer()
            let context = ModelContext(container)

            // Seed default data BEFORE exposing container to views
            do {
                try ExerciseSeeder.seedIfNeeded(context: context)
            } catch {
                print("⚠️ ExerciseSeeder failed: \(error.localizedDescription)")
                // Non-fatal: continue launch even if seeding fails
            }

            do {
                try OnDemandWorkoutSeeder.seedIfNeeded(context: context)
            } catch {
                print("⚠️ OnDemandWorkoutSeeder failed: \(error.localizedDescription)")
                // Non-fatal: continue launch even if seeding fails
            }

            let descriptor = FetchDescriptor<UserPreferences>()
            let preferences = try? context.fetch(descriptor)
            if preferences?.first?.hasCompletedOnboarding != true {
                showOnboarding = true
            }

            // Set appContainer last — this triggers the UI transition from loading screen
            let appContainer = AppContainer(modelContainer: container)
            self.appContainer = appContainer

            // Check subscription entitlements on launch
            await appContainer.subscriptionManager.checkEntitlements()

            // Update widget data with current weekly progress
            updateWidgetData(context: context, preferences: preferences?.first)
        } catch {
            fatalError("Failed to create model container: \(error)")
        }
    }

    private func updateWidgetData(context: ModelContext, preferences: UserPreferences?) {
        let calendar = Calendar.current
        guard let weekStart = calendar.dateInterval(of: .weekOfYear, for: Date())?.start else { return }

        // Use predicated fetch to avoid loading entire workout history (Issue 14)
        var descriptor = FetchDescriptor<WorkoutSession>(
            predicate: #Predicate<WorkoutSession> { session in
                session.completedAt != nil
            },
            sortBy: [SortDescriptor(\.completedAt, order: .reverse)]
        )
        descriptor.fetchLimit = 50 // Only need recent sessions

        let sessions = (try? context.fetch(descriptor)) ?? []
        let thisWeekCount = sessions.filter { session in
            session.status == .completed &&
            (session.completedAt ?? .distantPast) >= weekStart
        }.count

        WidgetDataWriter.updateWeeklyProgress(
            workoutsCompleted: thisWeekCount,
            weeklyGoal: preferences?.weeklyWorkoutGoal ?? 4,
            nextWorkoutName: nil,
            targetMuscles: []
        )
    }
}
