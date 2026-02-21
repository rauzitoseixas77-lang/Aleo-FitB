import Foundation
import SwiftData

struct MilestoneChecker {
    /// Check all milestones and award any that have been achieved
    static func checkAndAward(context: ModelContext) throws {
        let descriptor = FetchDescriptor<WorkoutSession>()
        let allSessions = try context.fetch(descriptor)
        let completedSessions = allSessions.filter { $0.status == .completed }

        let milestoneDescriptor = FetchDescriptor<Milestone>()
        let allMilestones = try context.fetch(milestoneDescriptor)

        // Calculate current stats
        let workoutCount = completedSessions.count
        let totalVolume = completedSessions.reduce(0.0) { $0 + $1.totalVolume }
        let totalCalories = completedSessions.reduce(0.0) { $0 + $1.estimatedCalories }

        // Get user preferences for streak calculation
        let prefsDescriptor = FetchDescriptor<UserPreferences>()
        let preferences = try context.fetch(prefsDescriptor).first ?? UserPreferences()

        let currentStreak = StreakCalculator.currentStreak(
            sessions: completedSessions,
            weeklyGoal: preferences.weeklyWorkoutGoal,
            weekStartDay: preferences.weekStartDay
        )

        // Check each milestone type
        for milestone in allMilestones where !milestone.isEarned {
            let shouldAward: Bool

            switch milestone.type {
            case .workoutCount:
                shouldAward = Double(workoutCount) >= milestone.threshold
            case .totalVolume:
                shouldAward = totalVolume >= milestone.threshold
            case .totalCalories:
                shouldAward = totalCalories >= milestone.threshold
            case .streakWeeks:
                shouldAward = Double(currentStreak) >= milestone.threshold
            case .personalRecord:
                // PR milestones are awarded separately when a new PR is set
                shouldAward = false
            }

            if shouldAward {
                milestone.isEarned = true
                milestone.earnedAt = Date()
            }
        }

        try context.save()
    }

    /// Seed the initial set of milestone definitions
    static func seedDefaultMilestones(context: ModelContext) throws {
        let existingDescriptor = FetchDescriptor<Milestone>()
        let existing = try context.fetch(existingDescriptor)

        // Only seed if no milestones exist
        guard existing.isEmpty else { return }

        let milestones: [Milestone] = [
            // Workout Count Milestones
            Milestone(
                type: .workoutCount,
                title: "First Forge",
                description: "Complete your first workout",
                threshold: 1,
                iconName: "figure.strengthtraining.traditional"
            ),
            Milestone(
                type: .workoutCount,
                title: "Iron Beginner",
                description: "Complete 10 workouts",
                threshold: 10,
                iconName: "trophy.fill"
            ),
            Milestone(
                type: .workoutCount,
                title: "Steel Warrior",
                description: "Complete 25 workouts",
                threshold: 25,
                iconName: "star.fill"
            ),
            Milestone(
                type: .workoutCount,
                title: "Titanium Champion",
                description: "Complete 50 workouts",
                threshold: 50,
                iconName: "medal.fill"
            ),
            Milestone(
                type: .workoutCount,
                title: "Century Club",
                description: "Complete 100 workouts",
                threshold: 100,
                iconName: "flame.fill"
            ),
            Milestone(
                type: .workoutCount,
                title: "Iron Master",
                description: "Complete 250 workouts",
                threshold: 250,
                iconName: "crown.fill"
            ),
            Milestone(
                type: .workoutCount,
                title: "Legend",
                description: "Complete 500 workouts",
                threshold: 500,
                iconName: "sparkles"
            ),
            Milestone(
                type: .workoutCount,
                title: "Immortal",
                description: "Complete 1000 workouts",
                threshold: 1000,
                iconName: "star.circle.fill"
            ),

            // Volume Milestones (in kg)
            Milestone(
                type: .totalVolume,
                title: "Volume Novice",
                description: "Lift 10,000 kg total",
                threshold: 10000,
                iconName: "scalemass.fill"
            ),
            Milestone(
                type: .totalVolume,
                title: "Volume Warrior",
                description: "Lift 50,000 kg total",
                threshold: 50000,
                iconName: "scalemass.fill"
            ),
            Milestone(
                type: .totalVolume,
                title: "Volume Beast",
                description: "Lift 100,000 kg total",
                threshold: 100000,
                iconName: "scalemass.fill"
            ),
            Milestone(
                type: .totalVolume,
                title: "Volume Titan",
                description: "Lift 250,000 kg total",
                threshold: 250000,
                iconName: "scalemass.fill"
            ),

            // Streak Milestones
            Milestone(
                type: .streakWeeks,
                title: "Consistency King",
                description: "4 week streak",
                threshold: 4,
                iconName: "calendar.badge.checkmark"
            ),
            Milestone(
                type: .streakWeeks,
                title: "Habit Hero",
                description: "8 week streak",
                threshold: 8,
                iconName: "calendar.badge.checkmark"
            ),
            Milestone(
                type: .streakWeeks,
                title: "Unstoppable",
                description: "12 week streak",
                threshold: 12,
                iconName: "calendar.badge.checkmark"
            ),
            Milestone(
                type: .streakWeeks,
                title: "Year Warrior",
                description: "52 week streak",
                threshold: 52,
                iconName: "calendar.badge.checkmark"
            ),

            // Calories Milestones
            Milestone(
                type: .totalCalories,
                title: "Calorie Crusher",
                description: "Burn 10,000 calories",
                threshold: 10000,
                iconName: "flame.fill"
            ),
            Milestone(
                type: .totalCalories,
                title: "Calorie Incinerator",
                description: "Burn 50,000 calories",
                threshold: 50000,
                iconName: "flame.fill"
            ),
            Milestone(
                type: .totalCalories,
                title: "Calorie Annihilator",
                description: "Burn 100,000 calories",
                threshold: 100000,
                iconName: "flame.fill"
            )
        ]

        for milestone in milestones {
            context.insert(milestone)
        }

        try context.save()
    }
}
