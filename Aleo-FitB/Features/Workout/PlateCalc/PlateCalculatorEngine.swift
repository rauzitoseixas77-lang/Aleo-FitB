import Foundation

struct PlateCalculatorEngine: PlateCalculating {

    func calculate(
        targetWeight: Double,
        barWeight: Double,
        availablePlates: [Double],
        hasCollars: Bool,
        collarWeight: Double
    ) -> PlateResult {
        // Calculate weight to load on each side
        let totalCollarWeight = hasCollars ? collarWeight * 2 : 0
        let remainingWeight = targetWeight - barWeight - totalCollarWeight

        guard remainingWeight > 0 else {
            // Target is lighter than bar + collars
            return PlateResult(
                platesPerSide: [],
                achievedWeight: barWeight + totalCollarWeight,
                targetWeight: targetWeight,
                isExact: abs(targetWeight - (barWeight + totalCollarWeight)) < 0.01
            )
        }

        let weightPerSide = remainingWeight / 2.0

        // Sort plates descending for greedy algorithm
        let sortedPlates = availablePlates.sorted(by: >)

        // Try to find exact match
        if let exactPlates = findExactMatch(
            targetWeightPerSide: weightPerSide,
            availablePlates: sortedPlates
        ) {
            let achievedWeight = barWeight + totalCollarWeight + (exactPlates.reduce(0, +) * 2)
            return PlateResult(
                platesPerSide: exactPlates,
                achievedWeight: achievedWeight,
                targetWeight: targetWeight,
                isExact: true
            )
        }

        // Find nearest achievable
        let nearestPlates = findNearestMatch(
            targetWeightPerSide: weightPerSide,
            availablePlates: sortedPlates
        )

        let achievedWeight = barWeight + totalCollarWeight + (nearestPlates.reduce(0, +) * 2)

        return PlateResult(
            platesPerSide: nearestPlates,
            achievedWeight: achievedWeight,
            targetWeight: targetWeight,
            isExact: false
        )
    }

    // MARK: - Exact Match (Greedy Algorithm)

    private func findExactMatch(
        targetWeightPerSide: Double,
        availablePlates: [Double]
    ) -> [Double]? {
        var remaining = targetWeightPerSide
        var selectedPlates: [Double] = []

        for plate in availablePlates {
            while remaining >= plate - 0.01 { // Allow small floating point tolerance
                selectedPlates.append(plate)
                remaining -= plate
            }
        }

        // Check if we achieved exact match (within tolerance)
        if abs(remaining) < 0.01 {
            return selectedPlates
        }

        return nil
    }

    // MARK: - Nearest Match

    private func findNearestMatch(
        targetWeightPerSide: Double,
        availablePlates: [Double]
    ) -> [Double] {
        // Try combinations to find nearest achievable weight
        // Start with greedy approach (will be slightly under target)
        var remaining = targetWeightPerSide
        var selectedPlates: [Double] = []

        for plate in availablePlates {
            while remaining >= plate {
                selectedPlates.append(plate)
                remaining -= plate
            }
        }

        // If nothing selected, use smallest plate
        if selectedPlates.isEmpty && !availablePlates.isEmpty {
            if let smallestPlate = availablePlates.last {
                selectedPlates.append(smallestPlate)
            }
        }

        return selectedPlates
    }
}

// MARK: - Extensions

extension PlateResult {
    var roundingMessage: String? {
        if isExact {
            return nil
        }

        let difference = achievedWeight - targetWeight
        if abs(difference) < 0.01 {
            return nil
        }

        if difference > 0 {
            return "Rounded up by \(String(format: "%.1f", difference)) lbs"
        } else {
            return "Rounded down by \(String(format: "%.1f", abs(difference))) lbs"
        }
    }
}
