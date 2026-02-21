import SwiftUI

struct WorkoutHistoryDetailView: View {
    let workout: WorkoutSession

    private var dateString: String {
        guard let completedAt = workout.completedAt else {
            return "Draft"
        }
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .short
        return formatter.string(from: completedAt)
    }

    private var durationString: String {
        let minutes = workout.totalDurationSeconds / 60
        let seconds = workout.totalDurationSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var body: some View {
        ZStack {
            AleoTheme.background.ignoresSafeArea()

            ScrollView {
                VStack(spacing: AleoTheme.spacingLG) {
                    // Header
                    headerSection

                    // Summary Stats
                    summaryStatsSection

                    // Exercise List
                    exercisesSection

                    // Notes
                    if !workout.notes.isEmpty {
                        notesSection
                    }
                }
                .padding(AleoTheme.spacingMD)
            }
        }
        .navigationTitle("Workout Details")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private var headerSection: some View {
        VStack(spacing: AleoTheme.spacingSM) {
            Text(workout.name)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(AleoTheme.textPrimary)
                .multilineTextAlignment(.center)

            Text(dateString)
                .font(AleoTheme.subheadlineFont)
                .foregroundStyle(AleoTheme.textSecondary)

            Text(durationString)
                .font(.system(size: 20, weight: .semibold, design: .rounded))
                .foregroundStyle(AleoTheme.primaryOrange)
        }
        .padding(AleoTheme.spacingMD)
    }

    @ViewBuilder
    private var summaryStatsSection: some View {
        HStack(spacing: AleoTheme.spacingMD) {
            AleoCard {
                VStack(spacing: AleoTheme.spacingXS) {
                    Text("Volume")
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textTertiary)
                        .textCase(.uppercase)
                    Text(String(format: "%.0f", workout.totalVolume))
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(AleoTheme.textPrimary)
                    Text(workout.volumeUnit)
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textSecondary)
                }
                .frame(maxWidth: .infinity)
            }

            AleoCard {
                VStack(spacing: AleoTheme.spacingXS) {
                    Text("Calories")
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textTertiary)
                        .textCase(.uppercase)
                    Text(String(format: "%.0f", workout.estimatedCalories))
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(AleoTheme.textPrimary)
                    Text("kcal")
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textSecondary)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }

    @ViewBuilder
    private var exercisesSection: some View {
        VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
            Text("Exercises")
                .font(AleoTheme.titleFont.weight(.bold))
                .foregroundStyle(AleoTheme.textPrimary)

            ForEach(workout.exerciseLogs.sorted(by: { $0.orderIndex < $1.orderIndex })) { exercise in
                exerciseCard(exercise)
            }
        }
    }

    @ViewBuilder
    private func exerciseCard(_ exercise: ExerciseLog) -> some View {
        AleoCard {
            VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
                // Exercise name
                Text(exercise.exerciseName)
                    .font(AleoTheme.headlineFont)
                    .foregroundStyle(AleoTheme.textPrimary)

                // Target muscles
                if !exercise.targetMuscles.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: AleoTheme.spacingSM) {
                            ForEach(exercise.targetMuscles, id: \.self) { muscle in
                                MuscleChip(name: muscle.displayName)
                            }
                        }
                    }
                }

                // Sets
                VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
                    ForEach(exercise.sets.sorted(by: { $0.orderIndex < $1.orderIndex })) { set in
                        setRow(set)
                    }
                }

                // Exercise notes
                if !exercise.notes.isEmpty {
                    Text(exercise.notes)
                        .font(AleoTheme.bodyFont)
                        .foregroundStyle(AleoTheme.textSecondary)
                        .padding(.top, AleoTheme.spacingXS)
                }
            }
        }
    }

    @ViewBuilder
    private func setRow(_ set: SetLog) -> some View {
        HStack {
            // Set number
            Text("Set \(set.orderIndex + 1)")
                .font(AleoTheme.subheadlineFont)
                .foregroundStyle(AleoTheme.textSecondary)
                .frame(width: 60, alignment: .leading)

            // Reps x Weight
            if let reps = set.completedReps, let weight = set.weight {
                Text("\(reps) × \(String(format: "%.1f", weight)) \(set.weightUnit)")
                    .font(AleoTheme.bodyFont)
                    .foregroundStyle(AleoTheme.textPrimary)
            } else if let duration = set.durationSeconds {
                Text("\(duration)s")
                    .font(AleoTheme.bodyFont)
                    .foregroundStyle(AleoTheme.textPrimary)
            }

            Spacer()

            // RiR
            if let rir = set.rir {
                Text("RiR: \(rir)")
                    .font(AleoTheme.captionFont)
                    .foregroundStyle(AleoTheme.textTertiary)
                    .padding(.horizontal, AleoTheme.spacingSM)
                    .padding(.vertical, AleoTheme.spacingXS)
                    .background(AleoTheme.surfaceElevated)
                    .clipShape(Capsule())
            }

            // Completion indicator
            if set.isCompleted {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(AleoTheme.success)
            }
        }
    }

    @ViewBuilder
    private var notesSection: some View {
        VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
            Text("Notes")
                .font(AleoTheme.titleFont.weight(.bold))
                .foregroundStyle(AleoTheme.textPrimary)

            AleoCard {
                Text(workout.notes)
                    .font(AleoTheme.bodyFont)
                    .foregroundStyle(AleoTheme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}
