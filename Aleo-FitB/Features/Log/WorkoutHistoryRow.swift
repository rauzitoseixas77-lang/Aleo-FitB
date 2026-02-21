import SwiftUI

struct WorkoutHistoryRow: View {
    let workout: WorkoutSession

    private var dateString: String {
        guard let completedAt = workout.completedAt else {
            return "DRAFT"
        }

        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, MMMM d"
        return formatter.string(from: completedAt).uppercased()
    }

    private var durationString: String {
        let minutes = workout.totalDurationSeconds / 60
        let seconds = workout.totalDurationSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
            HStack(alignment: .top) {
                // Dot indicator
                Circle()
                    .fill(AleoTheme.primaryOrange)
                    .frame(width: 8, height: 8)
                    .padding(.top, 6)

                VStack(alignment: .leading, spacing: AleoTheme.spacingXS) {
                    // Date
                    Text(dateString)
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textSecondary)

                    // Workout name
                    Text(workout.name)
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(AleoTheme.textPrimary)

                    // Duration
                    Text(durationString)
                        .font(AleoTheme.subheadlineFont)
                        .foregroundStyle(AleoTheme.textTertiary)
                }

                Spacer()

                // Chevron
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(AleoTheme.textTertiary)
            }

            // Muscle chips
            if !workout.targetMuscles.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: AleoTheme.spacingSM) {
                        ForEach(workout.targetMuscles.prefix(4), id: \.self) { muscle in
                            MuscleChip(name: muscle.displayName)
                        }
                        if workout.targetMuscles.count > 4 {
                            Text("+\(workout.targetMuscles.count - 4)")
                                .font(AleoTheme.captionFont)
                                .foregroundStyle(AleoTheme.textSecondary)
                        }
                    }
                }
            }
        }
        .padding(.vertical, AleoTheme.spacingSM)
    }
}
