//
//  FormatUtilsTests.swift
//  Aleo-FitBTests
//
//  Created by LEONARDO TEIXEIRA on 2/11/26.
//

import Testing
@testable import Aleo_FitB

@Suite("FormatUtils Tests")
struct FormatUtilsTests {

    // MARK: - Duration Formatting

    @Test("Duration formatting for 0 seconds")
    func testDurationZeroSeconds() {
        let result = FormatUtils.duration(seconds: 0)
        #expect(result == "0:00")
    }

    @Test("Duration formatting for 61 seconds")
    func testDuration61Seconds() {
        let result = FormatUtils.duration(seconds: 61)
        #expect(result == "1:01")
    }

    @Test("Duration formatting for 3661 seconds")
    func testDuration3661Seconds() {
        let result = FormatUtils.duration(seconds: 3661)
        #expect(result == "1:01:01")
    }

    @Test("Duration formatting for 90 seconds")
    func testDuration90Seconds() {
        let result = FormatUtils.duration(seconds: 90)
        #expect(result == "1:30")
    }

    @Test("Duration formatting for 3599 seconds")
    func testDuration3599Seconds() {
        let result = FormatUtils.duration(seconds: 3599)
        #expect(result == "59:59")
    }

    @Test("Duration formatting for 3600 seconds")
    func testDuration3600Seconds() {
        let result = FormatUtils.duration(seconds: 3600)
        #expect(result == "1:00:00")
    }

    @Test("Duration formatting for 7325 seconds")
    func testDuration7325Seconds() {
        let result = FormatUtils.duration(seconds: 7325)
        #expect(result == "2:02:05")
    }

    @Test("Duration formatting for 45 seconds")
    func testDuration45Seconds() {
        let result = FormatUtils.duration(seconds: 45)
        #expect(result == "0:45")
    }

    // MARK: - Weight Formatting

    @Test("Weight formatting for whole number")
    func testWeightFormattingWholeNumber() {
        let result = FormatUtils.weight(100, unit: "lb")
        #expect(result == "100 lb")
    }

    @Test("Weight formatting for decimal")
    func testWeightFormattingDecimal() {
        let result = FormatUtils.weight(135.5, unit: "lb")
        #expect(result == "135.5 lb")
    }

    @Test("Weight formatting for kg")
    func testWeightFormattingKg() {
        let result = FormatUtils.weight(80, unit: "kg")
        #expect(result == "80 kg")
    }

    @Test("Weight formatting for decimal kg")
    func testWeightFormattingDecimalKg() {
        let result = FormatUtils.weight(82.5, unit: "kg")
        #expect(result == "82.5 kg")
    }

    @Test("Weight formatting for 2.5 lb plates")
    func testWeightFormatting2Point5Plates() {
        let result = FormatUtils.weight(2.5, unit: "lb")
        #expect(result == "2.5 lb")
    }

    // MARK: - Volume Formatting

    @Test("Volume formatting for small numbers")
    func testVolumeFormattingSmallNumbers() {
        let result = FormatUtils.volume(500)
        #expect(result == "500")
    }

    @Test("Volume formatting for 999")
    func testVolumeFormatting999() {
        let result = FormatUtils.volume(999)
        #expect(result == "999")
    }

    @Test("Volume formatting for 1000")
    func testVolumeFormatting1000() {
        let result = FormatUtils.volume(1000)
        #expect(result == "1.0k")
    }

    @Test("Volume formatting for 1500")
    func testVolumeFormatting1500() {
        let result = FormatUtils.volume(1500)
        #expect(result == "1.5k")
    }

    @Test("Volume formatting for 12345")
    func testVolumeFormatting12345() {
        let result = FormatUtils.volume(12345)
        #expect(result == "12.3k")
    }

    @Test("Volume formatting for 9999")
    func testVolumeFormatting9999() {
        let result = FormatUtils.volume(9999)
        #expect(result == "10.0k")
    }

    // MARK: - Sets Reps Weight Formatting

    @Test("Sets reps weight formatting with weight")
    func testSetsRepsWeightFormattingWithWeight() {
        let result = FormatUtils.setsRepsWeight(sets: 3, reps: 10, weight: 135, unit: "lb")
        #expect(result == "3 sets · 10 reps · 135 lb")
    }

    @Test("Sets reps weight formatting with decimal weight")
    func testSetsRepsWeightFormattingWithDecimalWeight() {
        let result = FormatUtils.setsRepsWeight(sets: 4, reps: 8, weight: 82.5, unit: "kg")
        #expect(result == "4 sets · 8 reps · 82.5 kg")
    }

    @Test("Sets reps weight formatting without weight")
    func testSetsRepsWeightFormattingWithoutWeight() {
        let result = FormatUtils.setsRepsWeight(sets: 3, reps: 15, weight: nil, unit: "lb")
        #expect(result == "3 sets · 15 reps")
    }

    @Test("Sets reps weight formatting with zero weight")
    func testSetsRepsWeightFormattingWithZeroWeight() {
        let result = FormatUtils.setsRepsWeight(sets: 3, reps: 20, weight: 0, unit: "lb")
        #expect(result == "3 sets · 20 reps")
    }

    @Test("Sets reps weight formatting single set")
    func testSetsRepsWeightFormattingSingleSet() {
        let result = FormatUtils.setsRepsWeight(sets: 1, reps: 5, weight: 225, unit: "lb")
        #expect(result == "1 sets · 5 reps · 225 lb")
    }

    // MARK: - Streak Text Formatting

    @Test("Streak text for 0 weeks")
    func testStreakTextZeroWeeks() {
        let result = FormatUtils.streakText(weeks: 0)
        #expect(result == "No streak")
    }

    @Test("Streak text for 1 week")
    func testStreakTextOneWeek() {
        let result = FormatUtils.streakText(weeks: 1)
        #expect(result == "1 week")
    }

    @Test("Streak text for 2 weeks")
    func testStreakTextTwoWeeks() {
        let result = FormatUtils.streakText(weeks: 2)
        #expect(result == "2 weeks")
    }

    @Test("Streak text for 10 weeks")
    func testStreakTextTenWeeks() {
        let result = FormatUtils.streakText(weeks: 10)
        #expect(result == "10 weeks")
    }

    @Test("Streak text for 52 weeks")
    func testStreakText52Weeks() {
        let result = FormatUtils.streakText(weeks: 52)
        #expect(result == "52 weeks")
    }

    // MARK: - Weekly Goal Text Formatting

    @Test("Weekly goal text 0 of 4")
    func testWeeklyGoalText0Of4() {
        let result = FormatUtils.weeklyGoalText(completed: 0, goal: 4)
        #expect(result == "0/4 days")
    }

    @Test("Weekly goal text 2 of 4")
    func testWeeklyGoalText2Of4() {
        let result = FormatUtils.weeklyGoalText(completed: 2, goal: 4)
        #expect(result == "2/4 days")
    }

    @Test("Weekly goal text 4 of 4")
    func testWeeklyGoalText4Of4() {
        let result = FormatUtils.weeklyGoalText(completed: 4, goal: 4)
        #expect(result == "4/4 days")
    }

    @Test("Weekly goal text 5 of 4 (exceeded)")
    func testWeeklyGoalTextExceeded() {
        let result = FormatUtils.weeklyGoalText(completed: 5, goal: 4)
        #expect(result == "5/4 days")
    }

    @Test("Weekly goal text 1 of 7")
    func testWeeklyGoalText1Of7() {
        let result = FormatUtils.weeklyGoalText(completed: 1, goal: 7)
        #expect(result == "1/7 days")
    }

    // MARK: - Duration Minutes Formatting

    @Test("Duration minutes for 0 seconds")
    func testDurationMinutes0Seconds() {
        let result = FormatUtils.durationMinutes(seconds: 0)
        #expect(result == "0m")
    }

    @Test("Duration minutes for 60 seconds")
    func testDurationMinutes60Seconds() {
        let result = FormatUtils.durationMinutes(seconds: 60)
        #expect(result == "1m")
    }

    @Test("Duration minutes for 90 seconds")
    func testDurationMinutes90Seconds() {
        let result = FormatUtils.durationMinutes(seconds: 90)
        #expect(result == "1m")
    }

    @Test("Duration minutes for 3600 seconds")
    func testDurationMinutes3600Seconds() {
        let result = FormatUtils.durationMinutes(seconds: 3600)
        #expect(result == "60m")
    }

    @Test("Duration minutes for 5400 seconds")
    func testDurationMinutes5400Seconds() {
        let result = FormatUtils.durationMinutes(seconds: 5400)
        #expect(result == "90m")
    }

    // MARK: - Calories Formatting

    @Test("Calories formatting")
    func testCaloriesFormatting() {
        let result = FormatUtils.calories(250)
        #expect(result == "250 cal")
    }

    @Test("Calories formatting large number")
    func testCaloriesFormattingLargeNumber() {
        let result = FormatUtils.calories(1234.5)
        #expect(result == "1234 cal")
    }

    // MARK: - Percentage Formatting

    @Test("Percentage formatting")
    func testPercentageFormatting() {
        let result = FormatUtils.percentage(75)
        #expect(result == "75%")
    }

    @Test("Percentage formatting 100")
    func testPercentageFormatting100() {
        let result = FormatUtils.percentage(100)
        #expect(result == "100%")
    }

    @Test("Percentage formatting decimal")
    func testPercentageFormattingDecimal() {
        let result = FormatUtils.percentage(87.5)
        #expect(result == "87%")
    }
}
