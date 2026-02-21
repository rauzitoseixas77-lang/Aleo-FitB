import SwiftUI

struct PlateCalculatorView: View {
    @Environment(AppContainer.self) private var appContainer
    @Binding var targetWeight: Double
    let barWeight: Double
    let availablePlates: [Double]
    let weightUnit: String
    let hasCollars: Bool
    let collarWeight: Double

    init(
        targetWeight: Binding<Double>,
        barWeight: Double = 45,
        availablePlates: [Double] = [45, 25, 10, 5, 2.5],
        weightUnit: String = "lb",
        hasCollars: Bool = false,
        collarWeight: Double = 0
    ) {
        _targetWeight = targetWeight
        self.barWeight = barWeight
        self.availablePlates = availablePlates
        self.weightUnit = weightUnit
        self.hasCollars = hasCollars
        self.collarWeight = collarWeight
    }

    private var result: PlateResult? {
        appContainer.plateCalculator.calculate(
            targetWeight: targetWeight,
            barWeight: barWeight,
            availablePlates: availablePlates,
            hasCollars: hasCollars,
            collarWeight: collarWeight
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
            Text("Plate Calculator")
                .font(AleoTheme.headlineFont)
                .foregroundStyle(AleoTheme.textPrimary)

            HStack {
                Text("Target Weight")
                    .font(AleoTheme.bodyFont)
                    .foregroundStyle(AleoTheme.textSecondary)
                Spacer()
                HStack(spacing: 8) {
                    Button(action: { targetWeight = max(barWeight, targetWeight - 5) }) {
                        Image(systemName: "minus.circle.fill")
                            .foregroundStyle(AleoTheme.primaryOrange)
                    }
                    Text("\(Int(targetWeight)) \(weightUnit)")
                        .font(.system(.title3, design: .rounded, weight: .bold))
                        .foregroundStyle(AleoTheme.textPrimary)
                        .frame(width: 80)
                    Button(action: { targetWeight += 5 }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(AleoTheme.primaryOrange)
                    }
                }
            }

            if let result {
                HStack(spacing: 4) {
                    Text("Bar: \(Int(barWeight)) \(weightUnit)")
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textTertiary)
                    if hasCollars {
                        Text("+ Collars: \(Int(collarWeight * 2)) \(weightUnit)")
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textTertiary)
                    }
                }

                // Visual plate representation
                PlateVisualization(plates: result.platesPerSide, unit: weightUnit)

                if !result.isExact {
                    HStack {
                        Image(systemName: "info.circle")
                            .foregroundStyle(AleoTheme.warning)
                        Text("Nearest achievable: \(Int(result.achievedWeight)) \(weightUnit)")
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.warning)
                    }
                }

                // Plates per side list
                if !result.platesPerSide.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Per Side:")
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textTertiary)
                        Text(platesSummary(result.platesPerSide))
                            .font(AleoTheme.bodyFont)
                            .foregroundStyle(AleoTheme.textPrimary)
                    }
                }
            }
        }
        .padding(AleoTheme.spacingMD)
        .background(AleoTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))
    }

    private func platesSummary(_ plates: [Double]) -> String {
        var counts: [Double: Int] = [:]
        for plate in plates { counts[plate, default: 0] += 1 }
        return counts.sorted { $0.key > $1.key }
            .map { plate, count in
                let plateStr = plate.truncatingRemainder(dividingBy: 1) == 0
                    ? "\(Int(plate))"
                    : String(format: "%.1f", plate)
                return "\(count) x \(plateStr)"
            }
            .joined(separator: ", ")
    }
}

struct PlateVisualization: View {
    let plates: [Double]
    let unit: String

    var body: some View {
        HStack(alignment: .bottom, spacing: 2) {
            // Left plates (mirror)
            ForEach(Array(plates.reversed().enumerated()), id: \.offset) { _, plate in
                PlateRectangle(weight: plate, unit: unit)
            }

            // Bar
            RoundedRectangle(cornerRadius: 2)
                .fill(AleoTheme.textTertiary)
                .frame(width: 60, height: 8)

            // Right plates
            ForEach(Array(plates.enumerated()), id: \.offset) { _, plate in
                PlateRectangle(weight: plate, unit: unit)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AleoTheme.spacingSM)
    }
}

struct PlateRectangle: View {
    let weight: Double
    let unit: String

    private var height: CGFloat {
        let maxPlate: Double = unit == "kg" ? 20 : 45
        let ratio = min(weight / maxPlate, 1.0)
        return 20 + ratio * 40
    }

    private var color: Color {
        switch weight {
        case 45, 20: return AleoTheme.primaryOrange
        case 25: return AleoTheme.secondaryTeal
        case 10: return AleoTheme.success
        case 5, 2.5: return AleoTheme.warning
        default: return AleoTheme.textTertiary
        }
    }

    var body: some View {
        RoundedRectangle(cornerRadius: 2)
            .fill(color)
            .frame(width: 12, height: height)
    }
}
