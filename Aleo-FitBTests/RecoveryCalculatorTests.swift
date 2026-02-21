//
//  RecoveryCalculatorTests.swift
//  Aleo-FitBTests
//
//  Created by LEONARDO TEIXEIRA on 2/11/26.
//

import Testing
import Foundation
@testable import Aleo_FitB

@Suite("RecoveryCalculator Tests")
struct RecoveryCalculatorTests {

    let calculator = RecoveryCalculator()

    // MARK: - Fresh Muscle (No Previous Stimulus)

    @Test("Fresh muscle with no previous stimulus returns 100")
    func testFreshMuscleNoPreviousStimulus() {
        let state = RecoveryState(muscleGroup: .chest)
        let freshness = calculator.freshness(for: .chest, state: state, at: Date())

        #expect(freshness == 100.0)
    }

    // MARK: - Immediate After Stimulus

    @Test("Immediately after light stimulus, freshness is low")
    func testImmediatelyAfterLightStimulus() {
        let now = Date()
        var state = RecoveryState(muscleGroup: .chest)
        state = calculator.applyStimulus(to: state, volume: 2000, at: now)

        let freshness = calculator.freshness(for: .chest, state: state, at: now)

        #expect(freshness == 40.0) // Light volume (<3000) drops to 40
    }

    @Test("Immediately after moderate stimulus, freshness is lower")
    func testImmediatelyAfterModerateStimulus() {
        let now = Date()
        var state = RecoveryState(muscleGroup: .chest)
        state = calculator.applyStimulus(to: state, volume: 4000, at: now)

        let freshness = calculator.freshness(for: .chest, state: state, at: now)

        #expect(freshness == 25.0) // Moderate volume (3000-6000) drops to 25
    }

    @Test("Immediately after heavy stimulus, freshness is lowest")
    func testImmediatelyAfterHeavyStimulus() {
        let now = Date()
        var state = RecoveryState(muscleGroup: .chest)
        state = calculator.applyStimulus(to: state, volume: 8000, at: now)

        let freshness = calculator.freshness(for: .chest, state: state, at: now)

        #expect(freshness == 10.0) // Heavy volume (>6000) drops to 10
    }

    // MARK: - 24 Hours Recovery

    @Test("After 24 hours, partial recovery from light workout")
    func testPartialRecoveryAfter24HoursLight() {
        let now = Date()
        var state = RecoveryState(muscleGroup: .chest)
        state = calculator.applyStimulus(to: state, volume: 2000, at: now)

        let after24Hours = now.addingTimeInterval(24 * 3600)
        let freshness = calculator.freshness(for: .chest, state: state, at: after24Hours)

        // Light volume: base recovery 48 hours, factor 1.0
        // After 24h: 50% progress
        // Freshness: 40 + (100 - 40) * 0.5 = 40 + 30 = 70
        #expect(freshness == 70.0)
    }

    @Test("After 24 hours, partial recovery from moderate workout")
    func testPartialRecoveryAfter24HoursModerate() {
        let now = Date()
        var state = RecoveryState(muscleGroup: .chest)
        state = calculator.applyStimulus(to: state, volume: 4000, at: now)

        let after24Hours = now.addingTimeInterval(24 * 3600)
        let freshness = calculator.freshness(for: .chest, state: state, at: after24Hours)

        // Moderate volume: base recovery 48 hours, factor 1.25 = 60 hours
        // After 24h: 40% progress
        // Freshness: 25 + (100 - 25) * 0.4 = 25 + 30 = 55
        #expect(freshness == 55.0)
    }

    @Test("After 24 hours, partial recovery from heavy workout")
    func testPartialRecoveryAfter24HoursHeavy() {
        let now = Date()
        var state = RecoveryState(muscleGroup: .chest)
        state = calculator.applyStimulus(to: state, volume: 8000, at: now)

        let after24Hours = now.addingTimeInterval(24 * 3600)
        let freshness = calculator.freshness(for: .chest, state: state, at: after24Hours)

        // Heavy volume: base recovery 48 hours, factor 1.5 = 72 hours
        // After 24h: 33.33% progress
        // Freshness: 10 + (100 - 10) * 0.333... = 10 + 30 = 40
        let expected = 10.0 + (100.0 - 10.0) * (24.0 / 72.0)
        #expect(abs(freshness - expected) < 0.1)
    }

    // MARK: - 48 Hours Recovery

    @Test("After 48 hours, mostly recovered from light workout")
    func testMostlyRecoveredAfter48HoursLight() {
        let now = Date()
        var state = RecoveryState(muscleGroup: .chest)
        state = calculator.applyStimulus(to: state, volume: 2000, at: now)

        let after48Hours = now.addingTimeInterval(48 * 3600)
        let freshness = calculator.freshness(for: .chest, state: state, at: after48Hours)

        // Light volume: base recovery 48 hours
        // After 48h: 100% progress, fully recovered
        #expect(freshness == 100.0)
    }

    @Test("After 48 hours, partial recovery from moderate workout")
    func testPartialRecoveryAfter48HoursModerate() {
        let now = Date()
        var state = RecoveryState(muscleGroup: .chest)
        state = calculator.applyStimulus(to: state, volume: 4000, at: now)

        let after48Hours = now.addingTimeInterval(48 * 3600)
        let freshness = calculator.freshness(for: .chest, state: state, at: after48Hours)

        // Moderate volume: 60 hours total recovery
        // After 48h: 80% progress
        // Freshness: 25 + (100 - 25) * 0.8 = 25 + 60 = 85
        #expect(freshness == 85.0)
    }

    @Test("After 48 hours, partial recovery from heavy workout")
    func testPartialRecoveryAfter48HoursHeavy() {
        let now = Date()
        var state = RecoveryState(muscleGroup: .chest)
        state = calculator.applyStimulus(to: state, volume: 8000, at: now)

        let after48Hours = now.addingTimeInterval(48 * 3600)
        let freshness = calculator.freshness(for: .chest, state: state, at: after48Hours)

        // Heavy volume: 72 hours total recovery
        // After 48h: 66.67% progress
        // Freshness: 10 + (100 - 10) * 0.6667 = 10 + 60 = 70
        let expected = 10.0 + (100.0 - 10.0) * (48.0 / 72.0)
        #expect(abs(freshness - expected) < 0.1)
    }

    // MARK: - 72 Hours Recovery

    @Test("After 72 hours, fully recovered from all workout types")
    func testFullyRecoveredAfter72Hours() {
        let now = Date()

        // Light
        var lightState = RecoveryState(muscleGroup: .chest)
        lightState = calculator.applyStimulus(to: lightState, volume: 2000, at: now)
        let after72Hours = now.addingTimeInterval(72 * 3600)
        let lightFreshness = calculator.freshness(for: .chest, state: lightState, at: after72Hours)
        #expect(lightFreshness == 100.0)

        // Moderate
        var moderateState = RecoveryState(muscleGroup: .back)
        moderateState = calculator.applyStimulus(to: moderateState, volume: 4000, at: now)
        let moderateFreshness = calculator.freshness(for: .back, state: moderateState, at: after72Hours)
        #expect(moderateFreshness == 100.0)

        // Heavy
        var heavyState = RecoveryState(muscleGroup: .quadriceps)
        heavyState = calculator.applyStimulus(to: heavyState, volume: 8000, at: now)
        let heavyFreshness = calculator.freshness(for: .quadriceps, state: heavyState, at: after72Hours)
        #expect(heavyFreshness == 100.0)
    }

    // MARK: - Volume Recovery Comparison

    @Test("Light volume recovers faster than heavy volume")
    func testLightVolumeRecoversFaster() {
        let now = Date()

        var lightState = RecoveryState(muscleGroup: .chest)
        lightState = calculator.applyStimulus(to: lightState, volume: 2000, at: now)

        var heavyState = RecoveryState(muscleGroup: .back)
        heavyState = calculator.applyStimulus(to: heavyState, volume: 8000, at: now)

        let after36Hours = now.addingTimeInterval(36 * 3600)
        let lightFreshness = calculator.freshness(for: .chest, state: lightState, at: after36Hours)
        let heavyFreshness = calculator.freshness(for: .back, state: heavyState, at: after36Hours)

        #expect(lightFreshness > heavyFreshness)
    }

    // MARK: - Manual Adjustment

    @Test("Manual adjustment positive increases freshness")
    func testManualAdjustmentPositive() {
        let now = Date()
        var state = RecoveryState(muscleGroup: .chest)
        state = calculator.applyStimulus(to: state, volume: 4000, at: now)
        state.manualAdjustment = 20

        let freshness = calculator.freshness(for: .chest, state: state, at: now)

        // Moderate volume starts at 25, +20 adjustment = 45
        #expect(freshness == 45.0)
    }

    @Test("Manual adjustment negative decreases freshness")
    func testManualAdjustmentNegative() {
        let now = Date()
        var state = RecoveryState(muscleGroup: .chest)
        state = calculator.applyStimulus(to: state, volume: 2000, at: now)
        state.manualAdjustment = -20

        let freshness = calculator.freshness(for: .chest, state: state, at: now)

        // Light volume starts at 40, -20 adjustment = 20
        #expect(freshness == 20.0)
    }

    @Test("Manual adjustment clamped to 0-100 range (lower bound)")
    func testManualAdjustmentClampedLowerBound() {
        let now = Date()
        var state = RecoveryState(muscleGroup: .chest)
        state = calculator.applyStimulus(to: state, volume: 8000, at: now)
        state.manualAdjustment = -50

        let freshness = calculator.freshness(for: .chest, state: state, at: now)

        // Heavy volume starts at 10, -50 adjustment = -40, clamped to 0
        #expect(freshness == 0.0)
    }

    @Test("Manual adjustment clamped to 0-100 range (upper bound)")
    func testManualAdjustmentClampedUpperBound() {
        let now = Date()
        var state = RecoveryState(muscleGroup: .chest)
        state.manualAdjustment = 50 // No stimulus, so base is 100

        let freshness = calculator.freshness(for: .chest, state: state, at: now)

        // No stimulus = 100, +50 adjustment = 150, clamped to 100
        #expect(freshness == 100.0)
    }

    // MARK: - applyStimulus Tests

    @Test("applyStimulus sets correct values for light volume")
    func testApplyStimulusLightVolume() {
        let now = Date()
        var state = RecoveryState(muscleGroup: .chest)
        state = calculator.applyStimulus(to: state, volume: 2500, at: now)

        #expect(state.freshness == 40.0)
        #expect(state.lastStimulusDate == now)
        #expect(state.lastStimulusVolume == 2500.0)
        #expect(state.updatedAt == now)
    }

    @Test("applyStimulus sets correct values for moderate volume")
    func testApplyStimulusModerateVolume() {
        let now = Date()
        var state = RecoveryState(muscleGroup: .back)
        state = calculator.applyStimulus(to: state, volume: 4500, at: now)

        #expect(state.freshness == 25.0)
        #expect(state.lastStimulusDate == now)
        #expect(state.lastStimulusVolume == 4500.0)
        #expect(state.updatedAt == now)
    }

    @Test("applyStimulus sets correct values for heavy volume")
    func testApplyStimulusHeavyVolume() {
        let now = Date()
        var state = RecoveryState(muscleGroup: .quadriceps)
        state = calculator.applyStimulus(to: state, volume: 7000, at: now)

        #expect(state.freshness == 10.0)
        #expect(state.lastStimulusDate == now)
        #expect(state.lastStimulusVolume == 7000.0)
        #expect(state.updatedAt == now)
    }

    @Test("applyStimulus at boundary 3000 is moderate")
    func testApplyStimulusBoundary3000() {
        let now = Date()
        var state = RecoveryState(muscleGroup: .chest)
        state = calculator.applyStimulus(to: state, volume: 3000, at: now)

        #expect(state.freshness == 25.0) // 3000 >= 3000, so moderate
    }

    @Test("applyStimulus at boundary 6000 is heavy")
    func testApplyStimulusBoundary6000() {
        let now = Date()
        var state = RecoveryState(muscleGroup: .chest)
        state = calculator.applyStimulus(to: state, volume: 6000, at: now)

        #expect(state.freshness == 10.0) // 6000 >= 6000, so heavy
    }
}
