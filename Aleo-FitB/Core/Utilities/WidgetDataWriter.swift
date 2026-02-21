import Foundation
import WidgetKit

/// Writes workout data to a shared UserDefaults suite so the Widget extension can read it.
/// Both the main app target and widget target must belong to the same App Group.
enum WidgetDataWriter {

    /// The App Group identifier shared between the main app and widget extension.
    /// Must be configured in the Signing & Capabilities for both targets.
    static let appGroupId = "group.com.ironforge.app"

    private static var sharedDefaults: UserDefaults? {
        UserDefaults(suiteName: appGroupId)
    }

    // MARK: - Keys

    private enum Keys {
        static let workoutsCompleted = "widget_workoutsCompleted"
        static let weeklyGoal = "widget_weeklyGoal"
        static let nextWorkoutName = "widget_nextWorkoutName"
        static let targetMuscles = "widget_targetMuscles"
    }

    // MARK: - Write (Main App)

    static func updateWeeklyProgress(
        workoutsCompleted: Int,
        weeklyGoal: Int,
        nextWorkoutName: String?,
        targetMuscles: [String]
    ) {
        guard let defaults = sharedDefaults else { return }
        defaults.set(workoutsCompleted, forKey: Keys.workoutsCompleted)
        defaults.set(weeklyGoal, forKey: Keys.weeklyGoal)
        defaults.set(nextWorkoutName, forKey: Keys.nextWorkoutName)
        defaults.set(targetMuscles, forKey: Keys.targetMuscles)

        WidgetCenter.shared.reloadTimelines(ofKind: "WeeklyGoalWidget")
    }

    // MARK: - Read (Widget Extension)

    static func readWeeklyProgress() -> (workoutsCompleted: Int, weeklyGoal: Int, nextWorkoutName: String?, targetMuscles: [String]) {
        guard let defaults = sharedDefaults else {
            return (0, 4, nil, [])
        }
        return (
            workoutsCompleted: defaults.integer(forKey: Keys.workoutsCompleted),
            weeklyGoal: max(defaults.integer(forKey: Keys.weeklyGoal), 1),
            nextWorkoutName: defaults.string(forKey: Keys.nextWorkoutName),
            targetMuscles: defaults.stringArray(forKey: Keys.targetMuscles) ?? []
        )
    }
}
