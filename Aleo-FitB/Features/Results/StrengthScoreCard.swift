import SwiftUI

struct StrengthScoreCard: View {
    let categoryName: String
    let score: Int
    let trend: ResultsViewModel.TrendDirection
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            AleoCard {
                HStack {
                    VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
                        Text(categoryName)
                            .font(AleoTheme.headlineFont)
                            .foregroundStyle(AleoTheme.textPrimary)

                        HStack(alignment: .firstTextBaseline, spacing: AleoTheme.spacingXS) {
                            Text("\(score)")
                                .font(.system(size: 48, weight: .bold, design: .rounded))
                                .foregroundStyle(AleoTheme.primaryOrange)

                            Text("mSTRENGTH")
                                .font(AleoTheme.captionFont)
                                .foregroundStyle(AleoTheme.textTertiary)
                                .textCase(.uppercase)
                        }
                    }

                    Spacer()

                    // Trend indicator
                    trendIcon
                }
            }
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var trendIcon: some View {
        switch trend {
        case .up:
            Image(systemName: "arrow.up.right")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(AleoTheme.success)
        case .down:
            Image(systemName: "arrow.down.right")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(AleoTheme.destructive)
        case .neutral:
            Image(systemName: "arrow.right")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(AleoTheme.textTertiary)
        }
    }
}
