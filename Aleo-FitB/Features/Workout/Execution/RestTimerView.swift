import SwiftUI

struct RestTimerView: View {
    let timeRemaining: Int
    let onAddTime: () -> Void
    let onSubtractTime: () -> Void
    let onSkip: () -> Void

    private var progress: Double {
        // Assume standard rest time of 90 seconds for progress calculation
        let total = 90.0
        return max(0, min(1, Double(timeRemaining) / total))
    }

    var body: some View {
        VStack(spacing: AleoTheme.spacingXL) {
            Text("Rest Time")
                .font(AleoTheme.headlineFont)
                .foregroundStyle(AleoTheme.textSecondary)

            // Circular Progress Timer
            ZStack {
                // Background circle
                Circle()
                    .stroke(AleoTheme.surfaceElevated, lineWidth: 12)
                    .frame(width: 200, height: 200)

                // Progress circle
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        AleoTheme.primaryOrange,
                        style: StrokeStyle(lineWidth: 12, lineCap: .round)
                    )
                    .frame(width: 200, height: 200)
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 1), value: progress)

                // Time text
                VStack(spacing: AleoTheme.spacingXS) {
                    Text(formatTime(seconds: timeRemaining))
                        .font(.system(size: 56, weight: .bold, design: .rounded))
                        .foregroundStyle(AleoTheme.textPrimary)

                    Text("seconds")
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textSecondary)
                }
            }

            // Timer Controls
            HStack(spacing: AleoTheme.spacingLG) {
                // -30s button
                Button {
                    onSubtractTime()
                } label: {
                    VStack(spacing: AleoTheme.spacingXS) {
                        Image(systemName: "minus.circle.fill")
                            .font(.system(size: 44))
                            .foregroundStyle(AleoTheme.textSecondary)

                        Text("-30s")
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textTertiary)
                    }
                }

                // Skip button
                Button {
                    onSkip()
                } label: {
                    VStack(spacing: AleoTheme.spacingSM) {
                        Image(systemName: "forward.fill")
                            .font(.system(size: 32))
                            .foregroundStyle(AleoTheme.primaryOrange)
                            .padding(AleoTheme.spacingMD)
                            .background(AleoTheme.surfaceElevated)
                            .clipShape(Circle())

                        Text("Skip Rest")
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textSecondary)
                    }
                }

                // +30s button
                Button {
                    onAddTime()
                } label: {
                    VStack(spacing: AleoTheme.spacingXS) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 44))
                            .foregroundStyle(AleoTheme.primaryOrange)

                        Text("+30s")
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textTertiary)
                    }
                }
            }
        }
        .padding(AleoTheme.spacingXL)
        .background(AleoTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusLG))
        .shadow(color: .black.opacity(0.3), radius: 20, y: 10)
    }

    // MARK: - Helpers

    private func formatTime(seconds: Int) -> String {
        let mins = seconds / 60
        let secs = seconds % 60

        if mins > 0 {
            return String(format: "%d:%02d", mins, secs)
        } else {
            return "\(secs)"
        }
    }
}

#Preview {
    ZStack {
        AleoTheme.background
            .ignoresSafeArea()

        RestTimerView(
            timeRemaining: 75,
            onAddTime: {},
            onSubtractTime: {},
            onSkip: {}
        )
    }
}
