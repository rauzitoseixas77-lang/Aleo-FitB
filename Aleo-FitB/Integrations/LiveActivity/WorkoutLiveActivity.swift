import ActivityKit
import SwiftUI
#if canImport(WidgetKit)
import WidgetKit
#endif

// MARK: - Activity Attributes

struct WorkoutActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var currentExerciseName: String
        var currentSetNumber: Int
        var totalSets: Int
        var elapsedSeconds: Int
        var muscleGroups: [String]
        var isResting: Bool
        var restSecondsRemaining: Int?
    }

    var workoutName: String
    var totalExercises: Int
}

// MARK: - Live Activity Manager

@Observable
final class LiveActivityManager {
    private var currentActivity: Activity<WorkoutActivityAttributes>?

    func startActivity(workoutName: String, totalExercises: Int, firstExercise: String, totalSetsFirstExercise: Int) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }

        let attributes = WorkoutActivityAttributes(
            workoutName: workoutName,
            totalExercises: totalExercises
        )

        let state = WorkoutActivityAttributes.ContentState(
            currentExerciseName: firstExercise,
            currentSetNumber: 1,
            totalSets: totalSetsFirstExercise,
            elapsedSeconds: 0,
            muscleGroups: [],
            isResting: false,
            restSecondsRemaining: nil
        )

        do {
            currentActivity = try Activity.request(
                attributes: attributes,
                content: .init(state: state, staleDate: nil)
            )
        } catch {
            print("Failed to start live activity: \(error)")
        }
    }

    func updateActivity(state: WorkoutActivityAttributes.ContentState) {
        Task {
            await currentActivity?.update(
                ActivityContent(state: state, staleDate: nil)
            )
        }
    }

    func endActivity() {
        Task {
            await currentActivity?.end(nil, dismissalPolicy: .immediate)
            currentActivity = nil
        }
    }
}
