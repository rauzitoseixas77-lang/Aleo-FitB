//
//  PlateCalculatorTests.swift
//  Aleo-FitBTests
//
//  Created by LEONARDO TEIXEIRA on 2/11/26.
//

import Testing
@testable import Aleo_FitB

@Suite("PlateCalculatorEngine Tests")
struct PlateCalculatorTests {

    let calculator = PlateCalculatorEngine()

    // MARK: - Standard Plate Set (lb)

    @Test("135 lb with standard plates")
    func test135LbWithStandardPlates() {
        let result = calculator.calculate(
            targetWeight: 135,
            barWeight: 45,
            availablePlates: [45, 25, 10, 5, 2.5],
            hasCollars: false,
            collarWeight: 0
        )

        #expect(result.platesPerSide == [45.0])
        #expect(result.achievedWeight == 135.0)
        #expect(result.isExact == true)
    }

    @Test("225 lb with standard plates")
    func test225LbWithStandardPlates() {
        let result = calculator.calculate(
            targetWeight: 225,
            barWeight: 45,
            availablePlates: [45, 25, 10, 5, 2.5],
            hasCollars: false,
            collarWeight: 0
        )

        #expect(result.platesPerSide.sorted(by: >) == [45.0, 45.0])
        #expect(result.achievedWeight == 225.0)
        #expect(result.isExact == true)
    }

    @Test("315 lb with standard plates")
    func test315LbWithStandardPlates() {
        let result = calculator.calculate(
            targetWeight: 315,
            barWeight: 45,
            availablePlates: [45, 25, 10, 5, 2.5],
            hasCollars: false,
            collarWeight: 0
        )

        #expect(result.platesPerSide.sorted(by: >) == [45.0, 45.0, 45.0])
        #expect(result.achievedWeight == 315.0)
        #expect(result.isExact == true)
    }

    @Test("405 lb with standard plates")
    func test405LbWithStandardPlates() {
        let result = calculator.calculate(
            targetWeight: 405,
            barWeight: 45,
            availablePlates: [45, 25, 10, 5, 2.5],
            hasCollars: false,
            collarWeight: 0
        )

        #expect(result.platesPerSide.sorted(by: >) == [45.0, 45.0, 45.0, 45.0])
        #expect(result.achievedWeight == 405.0)
        #expect(result.isExact == true)
    }

    @Test("155 lb with standard plates")
    func test155LbWithStandardPlates() {
        let result = calculator.calculate(
            targetWeight: 155,
            barWeight: 45,
            availablePlates: [45, 25, 10, 5, 2.5],
            hasCollars: false,
            collarWeight: 0
        )

        #expect(result.platesPerSide.sorted(by: >) == [45.0, 10.0])
        #expect(result.achievedWeight == 155.0)
        #expect(result.isExact == true)
    }

    // MARK: - Kg Plates

    @Test("60 kg with standard kg plates")
    func test60KgWithStandardPlates() {
        let result = calculator.calculate(
            targetWeight: 60,
            barWeight: 20,
            availablePlates: [20, 10, 5, 2.5, 1.25],
            hasCollars: false,
            collarWeight: 0
        )

        #expect(result.platesPerSide == [20.0])
        #expect(result.achievedWeight == 60.0)
        #expect(result.isExact == true)
    }

    @Test("100 kg with standard kg plates")
    func test100KgWithStandardPlates() {
        let result = calculator.calculate(
            targetWeight: 100,
            barWeight: 20,
            availablePlates: [20, 10, 5, 2.5, 1.25],
            hasCollars: false,
            collarWeight: 0
        )

        #expect(result.platesPerSide.sorted(by: >) == [20.0, 20.0])
        #expect(result.achievedWeight == 100.0)
        #expect(result.isExact == true)
    }

    @Test("140 kg with standard kg plates")
    func test140KgWithStandardPlates() {
        let result = calculator.calculate(
            targetWeight: 140,
            barWeight: 20,
            availablePlates: [20, 10, 5, 2.5, 1.25],
            hasCollars: false,
            collarWeight: 0
        )

        #expect(result.platesPerSide.sorted(by: >) == [20.0, 20.0, 20.0])
        #expect(result.achievedWeight == 140.0)
        #expect(result.isExact == true)
    }

    // MARK: - Limited Inventory

    @Test("Limited inventory - only 45s and 10s")
    func testLimitedInventoryOnly45sAnd10s() {
        let result = calculator.calculate(
            targetWeight: 225,
            barWeight: 45,
            availablePlates: [45, 10],
            hasCollars: false,
            collarWeight: 0
        )

        #expect(result.platesPerSide.sorted(by: >) == [45.0, 45.0])
        #expect(result.achievedWeight == 225.0)
        #expect(result.isExact == true)
    }

    @Test("Limited inventory - cannot achieve exact")
    func testLimitedInventoryCannotAchieveExact() {
        let result = calculator.calculate(
            targetWeight: 200,
            barWeight: 45,
            availablePlates: [45, 10],
            hasCollars: false,
            collarWeight: 0
        )

        // (45 + 45 + 45) * 2 + 45 = 315, but we want 200
        // Best achievable: 45 + 45 + 10 + 10 + 10 = 120 per side = 285 total (too high)
        // or 45 + 45 + 10 + 10 = 110 per side = 265 total (too high)
        // or 45 + 45 + 10 = 100 per side = 245 total (too high)
        // or 45 + 45 = 90 per side = 225 total (too high)
        // or 45 + 10 + 10 + 10 = 75 per side = 195 total (closest under)
        #expect(result.achievedWeight < 200)
        #expect(result.isExact == false)
    }

    // MARK: - Odd Target Weight

    @Test("Odd target weight rounds to nearest achievable")
    func testOddTargetWeightRounding() {
        let result = calculator.calculate(
            targetWeight: 153,
            barWeight: 45,
            availablePlates: [45, 25, 10, 5, 2.5],
            hasCollars: false,
            collarWeight: 0
        )

        // Target per side: (153 - 45) / 2 = 54
        // Achievable: 45 + 10 = 55 per side = 155 total (too high)
        // or 45 + 5 + 2.5 = 52.5 per side = 150 total (closest under)
        #expect(result.achievedWeight <= 155)
        #expect(result.achievedWeight >= 150)
        #expect(result.isExact == false)
    }

    // MARK: - Zero and Negative Cases

    @Test("Zero target weight returns just bar")
    func testZeroTargetWeight() {
        let result = calculator.calculate(
            targetWeight: 0,
            barWeight: 45,
            availablePlates: [45, 25, 10, 5, 2.5],
            hasCollars: false,
            collarWeight: 0
        )

        #expect(result.platesPerSide.isEmpty)
        #expect(result.achievedWeight == 45.0)
    }

    @Test("Weight less than bar weight returns just bar")
    func testWeightLessThanBar() {
        let result = calculator.calculate(
            targetWeight: 20,
            barWeight: 45,
            availablePlates: [45, 25, 10, 5, 2.5],
            hasCollars: false,
            collarWeight: 0
        )

        #expect(result.platesPerSide.isEmpty)
        #expect(result.achievedWeight == 45.0)
        #expect(result.isExact == false)
    }

    // MARK: - Collar Weight

    @Test("Collar weight inclusion")
    func testCollarWeightInclusion() {
        let result = calculator.calculate(
            targetWeight: 135,
            barWeight: 45,
            availablePlates: [45, 25, 10, 5, 2.5],
            hasCollars: true,
            collarWeight: 2.5
        )

        // Total collar weight: 2.5 * 2 = 5
        // Remaining: 135 - 45 - 5 = 85
        // Per side: 85 / 2 = 42.5
        // Achievable: 25 + 10 + 5 + 2.5 = 42.5
        #expect(result.achievedWeight == 135.0)
        #expect(result.isExact == true)
    }

    @Test("Collar weight with different target")
    func testCollarWeightWithDifferentTarget() {
        let result = calculator.calculate(
            targetWeight: 100,
            barWeight: 45,
            availablePlates: [45, 25, 10, 5, 2.5],
            hasCollars: true,
            collarWeight: 2.5
        )

        // Total collar weight: 2.5 * 2 = 5
        // Remaining: 100 - 45 - 5 = 50
        // Per side: 50 / 2 = 25
        #expect(result.platesPerSide == [25.0])
        #expect(result.achievedWeight == 100.0)
        #expect(result.isExact == true)
    }

    // MARK: - Empty Inventory

    @Test("Empty plate inventory returns just bar")
    func testEmptyPlateInventory() {
        let result = calculator.calculate(
            targetWeight: 135,
            barWeight: 45,
            availablePlates: [],
            hasCollars: false,
            collarWeight: 0
        )

        #expect(result.platesPerSide.isEmpty)
        #expect(result.achievedWeight == 45.0)
        #expect(result.isExact == false)
    }

    // MARK: - Very Large Target Weight

    @Test("Very large target weight")
    func testVeryLargeTargetWeight() {
        let result = calculator.calculate(
            targetWeight: 1000,
            barWeight: 45,
            availablePlates: [45, 25, 10, 5, 2.5],
            hasCollars: false,
            collarWeight: 0
        )

        // Per side: (1000 - 45) / 2 = 477.5
        // Using 45s: 477.5 / 45 = 10.6... so use 10x 45s = 450 per side
        // Plus smaller plates to get closer
        #expect(result.achievedWeight <= 1000)
        #expect(result.platesPerSide.count > 10)
    }

    // MARK: - isExact Flag Accuracy

    @Test("isExact flag is true for exact matches")
    func testIsExactFlagForExactMatches() {
        let result = calculator.calculate(
            targetWeight: 225,
            barWeight: 45,
            availablePlates: [45, 25, 10, 5, 2.5],
            hasCollars: false,
            collarWeight: 0
        )

        #expect(result.isExact == true)
        #expect(abs(result.achievedWeight - result.targetWeight) < 0.01)
    }

    @Test("isExact flag is false for rounded weights")
    func testIsExactFlagForRoundedWeights() {
        let result = calculator.calculate(
            targetWeight: 151,
            barWeight: 45,
            availablePlates: [45, 25, 10, 5],
            hasCollars: false,
            collarWeight: 0
        )

        // Target per side: (151 - 45) / 2 = 53
        // Cannot achieve exactly 53 with [45, 25, 10, 5]
        // Best: 45 + 5 = 50 or 45 + 10 = 55
        #expect(result.isExact == false)
        #expect(result.achievedWeight != result.targetWeight)
    }

    @Test("Target equals bar weight")
    func testTargetEqualsBarWeight() {
        let result = calculator.calculate(
            targetWeight: 45,
            barWeight: 45,
            availablePlates: [45, 25, 10, 5, 2.5],
            hasCollars: false,
            collarWeight: 0
        )

        #expect(result.platesPerSide.isEmpty)
        #expect(result.achievedWeight == 45.0)
        #expect(result.isExact == true)
    }

    @Test("Complex combination with multiple plate sizes")
    func testComplexCombination() {
        let result = calculator.calculate(
            targetWeight: 187.5,
            barWeight: 45,
            availablePlates: [45, 25, 10, 5, 2.5],
            hasCollars: false,
            collarWeight: 0
        )

        // Per side target is 71.25, which is impossible with 2.5 lb plate increments.
        #expect(result.isExact == false)
        #expect(result.achievedWeight == 185.0)
        #expect(result.targetWeight == 187.5)
    }
}
