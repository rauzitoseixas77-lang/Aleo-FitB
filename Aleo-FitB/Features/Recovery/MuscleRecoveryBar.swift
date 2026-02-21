import SwiftUI

struct MuscleRecoveryBar: View {
    let muscleName: String
    let freshness: Double
    let color: Color
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: AleoTheme.spacingMD) {
                // Muscle name
                Text(muscleName)
                    .font(AleoTheme.subheadlineFont)
                    .foregroundStyle(AleoTheme.textPrimary)
                    .frame(width: 100, alignment: .leading)

                // Progress bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        // Background track
                        RoundedRectangle(cornerRadius: 4)
                            .fill(AleoTheme.surfaceElevated)
                            .frame(height: 8)

                        // Filled portion
                        RoundedRectangle(cornerRadius: 4)
                            .fill(color)
                            .frame(width: geometry.size.width * (freshness / 100), height: 8)
                    }
                }
                .frame(height: 8)

                // Percentage label
                Text("\(Int(freshness))%")
                    .font(AleoTheme.captionFont)
                    .foregroundStyle(AleoTheme.textSecondary)
                    .frame(width: 40, alignment: .trailing)
                    .monospacedDigit()
            }
            .padding(.vertical, AleoTheme.spacingXS)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
