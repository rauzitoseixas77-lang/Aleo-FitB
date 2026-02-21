import Foundation

struct StreakCalculator {
    /// Calculate current streak in consecutive weeks meeting the goal
    static func currentStreak(sessions: [WorkoutSession], weeklyGoal: Int, weekStartDay: Int, from date: Date = Date()) -> Int {
        let calendar = Calendar.current
        var streak = 0
        var currentDate = date

        // Check weeks backwards until we find a week that didn't meet the goal
        while true {
            let weekStart = startOfWeek(for: currentDate, weekStartDay: weekStartDay, calendar: calendar)
            let weekEnd = calendar.date(byAdding: .day, value: 7, to: weekStart) ?? weekStart

            // Don't count future weeks
            if weekStart > date {
                break
            }

            let workoutsInWeek = sessions.filter { session in
                guard session.status == .completed else { return false }
                guard let completedAt = session.completedAt else { return false }
                return completedAt >= weekStart && completedAt < weekEnd
            }

            if workoutsInWeek.count >= weeklyGoal {
                streak += 1
                // Move to previous week
                currentDate = calendar.date(byAdding: .day, value: -7, to: currentDate) ?? currentDate
            } else {
                // Streak broken
                break
            }
        }

        return streak
    }

    /// Get workouts for a specific week
    static func workoutsInWeek(sessions: [WorkoutSession], weekStartDay: Int, containing date: Date) -> [WorkoutSession] {
        let calendar = Calendar.current
        let weekStart = startOfWeek(for: date, weekStartDay: weekStartDay, calendar: calendar)
        let weekEnd = calendar.date(byAdding: .day, value: 7, to: weekStart) ?? weekStart

        return sessions.filter { session in
            guard session.status == .completed else { return false }
            guard let completedAt = session.completedAt else { return false }
            return completedAt >= weekStart && completedAt < weekEnd
        }
    }

    /// Check if weekly goal was met for the week containing the given date
    static func isGoalMet(sessions: [WorkoutSession], weeklyGoal: Int, weekStartDay: Int, for date: Date) -> Bool {
        let workouts = workoutsInWeek(sessions: sessions, weekStartDay: weekStartDay, containing: date)
        return workouts.count >= weeklyGoal
    }

    /// Get the start of the week for a given date
    private static func startOfWeek(for date: Date, weekStartDay: Int, calendar: Calendar) -> Date {
        var components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
        components.weekday = weekStartDay
        return calendar.date(from: components) ?? date
    }

    /// Get workouts for each day of the current week with duration
    static func currentWeekData(sessions: [WorkoutSession], weekStartDay: Int, from date: Date = Date()) -> [(date: Date, duration: Int)] {
        let calendar = Calendar.current
        let weekStart = startOfWeek(for: date, weekStartDay: weekStartDay, calendar: calendar)

        var weekData: [(date: Date, duration: Int)] = []

        for dayOffset in 0..<7 {
            guard let dayDate = calendar.date(byAdding: .day, value: dayOffset, to: weekStart) else { continue }

            let startOfDay = calendar.startOfDay(for: dayDate)
            let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) ?? startOfDay

            let workoutsOnDay = sessions.filter { session in
                guard session.status == .completed else { return false }
                guard let completedAt = session.completedAt else { return false }
                return completedAt >= startOfDay && completedAt < endOfDay
            }

            let totalDuration = workoutsOnDay.reduce(0) { $0 + $1.totalDurationSeconds }
            weekData.append((date: dayDate, duration: totalDuration))
        }

        return weekData
    }
}
