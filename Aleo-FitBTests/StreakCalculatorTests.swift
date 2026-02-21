//
//  StreakCalculatorTests.swift
//  Aleo-FitBTests
//
//  Created by LEONARDO TEIXEIRA on 2/11/26.
//

import Testing
import Foundation
@testable import Aleo_FitB

@Suite("StreakCalculator Tests")
struct StreakCalculatorTests {

    // MARK: - No Sessions

    @Test("No sessions returns streak of 0")
    func testNoSessions() {
        let sessions: [WorkoutSession] = []
        let streak = StreakCalculator.currentStreak(
            sessions: sessions,
            weeklyGoal: 3,
            weekStartDay: 2,
            from: Date()
        )

        #expect(streak == 0)
    }

    // MARK: - One Week Meeting Goal

    @Test("One week meeting goal returns streak of 1")
    func testOneWeekMeetingGoal() {
        let calendar = Calendar.current
        let now = Date()

        // Create 3 sessions in the current week
        let sessions: [WorkoutSession] = (0..<3).map { dayOffset in
            let session = WorkoutSession(name: "Workout \(dayOffset)")
            session.status = .completed
            session.completedAt = calendar.date(byAdding: .day, value: -dayOffset, to: now)
            return session
        }

        let streak = StreakCalculator.currentStreak(
            sessions: sessions,
            weeklyGoal: 3,
            weekStartDay: 2,
            from: now
        )

        #expect(streak == 1)
    }

    // MARK: - Two Consecutive Weeks Meeting Goal

    @Test("Two consecutive weeks meeting goal returns streak of 2")
    func testTwoConsecutiveWeeksMeetingGoal() {
        let calendar = Calendar.current
        let now = Date()

        var sessions: [WorkoutSession] = []

        // Current week: 3 sessions
        for dayOffset in 0..<3 {
            let session = WorkoutSession(name: "Week 1 - Day \(dayOffset)")
            session.status = .completed
            session.completedAt = calendar.date(byAdding: .day, value: -dayOffset, to: now)
            sessions.append(session)
        }

        // Previous week: 3 sessions
        for dayOffset in 7..<10 {
            let session = WorkoutSession(name: "Week 2 - Day \(dayOffset)")
            session.status = .completed
            session.completedAt = calendar.date(byAdding: .day, value: -dayOffset, to: now)
            sessions.append(session)
        }

        let streak = StreakCalculator.currentStreak(
            sessions: sessions,
            weeklyGoal: 3,
            weekStartDay: 2,
            from: now
        )

        #expect(streak == 2)
    }

    // MARK: - Week Missed Breaks Streak

    @Test("Week missed breaks streak")
    func testWeekMissedBreaksStreak() {
        let calendar = Calendar.current
        let now = Date()

        var sessions: [WorkoutSession] = []

        // Current week: 3 sessions
        for dayOffset in 0..<3 {
            let session = WorkoutSession(name: "Week 1")
            session.status = .completed
            session.completedAt = calendar.date(byAdding: .day, value: -dayOffset, to: now)
            sessions.append(session)
        }

        // Previous week: 2 sessions (doesn't meet goal of 3)
        for dayOffset in 7..<9 {
            let session = WorkoutSession(name: "Week 2")
            session.status = .completed
            session.completedAt = calendar.date(byAdding: .day, value: -dayOffset, to: now)
            sessions.append(session)
        }

        // Week before that: 3 sessions
        for dayOffset in 14..<17 {
            let session = WorkoutSession(name: "Week 3")
            session.status = .completed
            session.completedAt = calendar.date(byAdding: .day, value: -dayOffset, to: now)
            sessions.append(session)
        }

        let streak = StreakCalculator.currentStreak(
            sessions: sessions,
            weeklyGoal: 3,
            weekStartDay: 2,
            from: now
        )

        // Streak should be 1 (only current week), broken by previous week
        #expect(streak == 1)
    }

    // MARK: - Goal of 1 Workout Per Week

    @Test("Goal of 1 workout per week with exactly 1 per week")
    func testGoalOf1WorkoutPerWeek() {
        let calendar = Calendar.current
        let now = Date()

        var sessions: [WorkoutSession] = []

        // 4 consecutive weeks, 1 workout each
        for weekOffset in 0..<4 {
            let session = WorkoutSession(name: "Week \(weekOffset)")
            session.status = .completed
            session.completedAt = calendar.date(byAdding: .day, value: -(weekOffset * 7 + 1), to: now)
            sessions.append(session)
        }

        let streak = StreakCalculator.currentStreak(
            sessions: sessions,
            weeklyGoal: 1,
            weekStartDay: 2,
            from: now
        )

        #expect(streak == 4)
    }

    // MARK: - Goal Higher Than Actual Workouts

    @Test("Goal higher than actual workouts returns streak of 0")
    func testGoalHigherThanActualWorkouts() {
        let calendar = Calendar.current
        let now = Date()

        // Current week: 2 sessions, but goal is 5
        let sessions: [WorkoutSession] = (0..<2).map { dayOffset in
            let session = WorkoutSession(name: "Workout \(dayOffset)")
            session.status = .completed
            session.completedAt = calendar.date(byAdding: .day, value: -dayOffset, to: now)
            return session
        }

        let streak = StreakCalculator.currentStreak(
            sessions: sessions,
            weeklyGoal: 5,
            weekStartDay: 2,
            from: now
        )

        #expect(streak == 0)
    }

    // MARK: - Week Start Boundary (Monday vs Sunday)

    @Test("Monday week start boundary")
    func testMondayWeekStartBoundary() {
        let calendar = Calendar.current
        let now = Date()

        // Find current Monday
        var components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now)
        components.weekday = 2 // Monday
        guard let monday = calendar.date(from: components) else {
            Issue.record("Could not create Monday date")
            return
        }

        // 3 sessions this week starting from Monday
        let sessions: [WorkoutSession] = (0..<3).map { dayOffset in
            let session = WorkoutSession(name: "Workout \(dayOffset)")
            session.status = .completed
            session.completedAt = calendar.date(byAdding: .day, value: dayOffset, to: monday)
            return session
        }

        let streak = StreakCalculator.currentStreak(
            sessions: sessions,
            weeklyGoal: 3,
            weekStartDay: 2, // Monday
            from: now
        )

        #expect(streak == 1)
    }

    @Test("Sunday week start boundary")
    func testSundayWeekStartBoundary() {
        let calendar = Calendar.current
        let now = Date()

        // Find current Sunday
        var components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now)
        components.weekday = 1 // Sunday
        guard let sunday = calendar.date(from: components) else {
            Issue.record("Could not create Sunday date")
            return
        }

        // 3 sessions this week starting from Sunday
        let sessions: [WorkoutSession] = (0..<3).map { dayOffset in
            let session = WorkoutSession(name: "Workout \(dayOffset)")
            session.status = .completed
            session.completedAt = calendar.date(byAdding: .day, value: dayOffset, to: sunday)
            return session
        }

        let streak = StreakCalculator.currentStreak(
            sessions: sessions,
            weeklyGoal: 3,
            weekStartDay: 1, // Sunday
            from: now
        )

        #expect(streak == 1)
    }

    // MARK: - Sessions on Different Days of Same Week

    @Test("Sessions on different days of same week count correctly")
    func testSessionsOnDifferentDaysOfSameWeek() {
        let calendar = Calendar.current
        let now = Date()

        // Create sessions on Monday, Wednesday, Friday of current week
        var components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now)
        components.weekday = 2 // Monday
        guard let monday = calendar.date(from: components) else {
            Issue.record("Could not create Monday date")
            return
        }

        let sessions: [WorkoutSession] = [
            {
                let session = WorkoutSession(name: "Monday")
                session.status = .completed
                session.completedAt = monday
                return session
            }(),
            {
                let session = WorkoutSession(name: "Wednesday")
                session.status = .completed
                session.completedAt = calendar.date(byAdding: .day, value: 2, to: monday)
                return session
            }(),
            {
                let session = WorkoutSession(name: "Friday")
                session.status = .completed
                session.completedAt = calendar.date(byAdding: .day, value: 4, to: monday)
                return session
            }()
        ]

        let streak = StreakCalculator.currentStreak(
            sessions: sessions,
            weeklyGoal: 3,
            weekStartDay: 2,
            from: now
        )

        #expect(streak == 1)
    }

    // MARK: - Draft/Cancelled Sessions Don't Count

    @Test("Draft and cancelled sessions don't count toward streak")
    func testDraftAndCancelledSessionsDontCount() {
        let calendar = Calendar.current
        let now = Date()

        var sessions: [WorkoutSession] = []

        // 2 completed sessions
        for dayOffset in 0..<2 {
            let session = WorkoutSession(name: "Completed \(dayOffset)")
            session.status = .completed
            session.completedAt = calendar.date(byAdding: .day, value: -dayOffset, to: now)
            sessions.append(session)
        }

        // 1 draft session
        let draft = WorkoutSession(name: "Draft")
        draft.status = .draft
        sessions.append(draft)

        // 1 cancelled session
        let cancelled = WorkoutSession(name: "Cancelled")
        cancelled.status = .cancelled
        cancelled.completedAt = now
        sessions.append(cancelled)

        let streak = StreakCalculator.currentStreak(
            sessions: sessions,
            weeklyGoal: 3,
            weekStartDay: 2,
            from: now
        )

        // Only 2 completed sessions, goal is 3, so streak = 0
        #expect(streak == 0)
    }

    // MARK: - Exceeding Weekly Goal

    @Test("Exceeding weekly goal still counts as meeting goal")
    func testExceedingWeeklyGoal() {
        let calendar = Calendar.current
        let now = Date()

        // 6 sessions this week, goal is 3
        let sessions: [WorkoutSession] = (0..<6).map { dayOffset in
            let session = WorkoutSession(name: "Workout \(dayOffset)")
            session.status = .completed
            session.completedAt = calendar.date(byAdding: .day, value: -dayOffset, to: now)
            return session
        }

        let streak = StreakCalculator.currentStreak(
            sessions: sessions,
            weeklyGoal: 3,
            weekStartDay: 2,
            from: now
        )

        #expect(streak == 1)
    }

    // MARK: - Long Streak

    @Test("Long streak of 8 weeks")
    func testLongStreak() {
        let calendar = Calendar.current
        let now = Date()

        var sessions: [WorkoutSession] = []

        // 8 weeks, 4 workouts each week
        for weekOffset in 0..<8 {
            for dayOffset in 0..<4 {
                let session = WorkoutSession(name: "Week \(weekOffset) - Day \(dayOffset)")
                session.status = .completed
                let daysAgo = weekOffset * 7 + dayOffset
                session.completedAt = calendar.date(byAdding: .day, value: -daysAgo, to: now)
                sessions.append(session)
            }
        }

        let streak = StreakCalculator.currentStreak(
            sessions: sessions,
            weeklyGoal: 4,
            weekStartDay: 2,
            from: now
        )

        #expect(streak == 8)
    }
}
