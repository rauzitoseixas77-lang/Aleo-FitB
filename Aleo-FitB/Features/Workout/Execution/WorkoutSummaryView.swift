import SwiftUI
import SwiftData

struct WorkoutSummaryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    let session: WorkoutSession

    @State private var showSaveTemplate = false
    @State private var showDurationEditor = false
    @State private var editedDurationMinutes: Double = 0
    @State private var personalRecords: [String] = []

    var body: some View {
        ZStack {
            AleoTheme.background
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: AleoTheme.spacingLG) {
                    // Success Header
                    successHeader

                    // Stats Grid
                    statsGrid

                    // Muscles Worked
                    musclesSection

                    // PRs Section (if any)
                    if !personalRecords.isEmpty {
                        prsSection
                    }

                    // Exercise Summary
                    exerciseSummarySection

                    // Actions
                    actionsSection
                }
                .padding(AleoTheme.spacingLG)
            }
        }
        .navigationTitle("Workout Complete")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .foregroundStyle(AleoTheme.textSecondary)
                }
            }
        }
        .sheet(isPresented: $showDurationEditor) {
            durationEditorSheet
        }
        .task {
            personalRecords = calculatePersonalRecords()
        }
    }

    // MARK: - Success Header

    private var successHeader: some View {
        VStack(spacing: AleoTheme.spacingMD) {
            ZStack {
                Circle()
                    .fill(AleoTheme.success.opacity(0.2))
                    .frame(width: 100, height: 100)

                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(AleoTheme.success)
            }

            Text("Workout Completed!")
                .font(AleoTheme.titleFont)
                .foregroundStyle(AleoTheme.textPrimary)

            Text(session.name)
                .font(AleoTheme.headlineFont)
                .foregroundStyle(AleoTheme.textSecondary)
        }
        .padding(.vertical, AleoTheme.spacingLG)
    }

    // MARK: - Stats Grid

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: AleoTheme.spacingMD) {
            statCard(
                icon: "clock.fill",
                label: "Duration",
                value: formatDuration(seconds: session.totalDurationSeconds)
            )

            statCard(
                icon: "scalemass.fill",
                label: "Total Volume",
                value: "\(Int(session.totalVolume)) \(session.volumeUnit)"
            )

            statCard(
                icon: "flame.fill",
                label: "Calories",
                value: "\(Int(session.estimatedCalories))"
            )

            statCard(
                icon: "figure.strengthtraining.traditional",
                label: "Exercises",
                value: "\(session.exerciseLogs.count)"
            )
        }
    }

    private func statCard(icon: String, label: String, value: String) -> some View {
        AleoCard {
            VStack(spacing: AleoTheme.spacingSM) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(AleoTheme.primaryOrange)

                Text(value)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(AleoTheme.textPrimary)

                Text(label)
                    .font(AleoTheme.captionFont)
                    .foregroundStyle(AleoTheme.textSecondary)
                    .textCase(.uppercase)
            }
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Muscles Section

    private var musclesSection: some View {
        VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
            Text("Muscles Worked")
                .font(AleoTheme.headlineFont)
                .foregroundStyle(AleoTheme.textPrimary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AleoTheme.spacingSM) {
                    ForEach(session.targetMuscles) { muscle in
                        MuscleChip(
                            name: muscle.displayName,
                            color: AleoTheme.primaryOrange
                        )
                    }
                }
            }
        }
    }

    // MARK: - PRs Section

    private var prsSection: some View {
        VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
            Text("Personal Records")
                .font(AleoTheme.headlineFont)
                .foregroundStyle(AleoTheme.textPrimary)

            AleoCard {
                VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
                    ForEach(personalRecords, id: \.self) { pr in
                        HStack {
                            Image(systemName: "trophy.fill")
                                .foregroundStyle(AleoTheme.warning)

                            Text(pr)
                                .font(AleoTheme.subheadlineFont)
                                .foregroundStyle(AleoTheme.textPrimary)

                            Spacer()
                        }
                    }
                }
            }
        }
    }

    // MARK: - Exercise Summary

    private var exerciseSummarySection: some View {
        VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
            Text("Exercise Breakdown")
                .font(AleoTheme.headlineFont)
                .foregroundStyle(AleoTheme.textPrimary)

            VStack(spacing: AleoTheme.spacingSM) {
                ForEach(session.exerciseLogs.sorted(by: { $0.orderIndex < $1.orderIndex })) { exerciseLog in
                    exerciseRow(exerciseLog: exerciseLog)
                }
            }
        }
    }

    private func exerciseRow(exerciseLog: ExerciseLog) -> some View {
        AleoCard {
            VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
                Text(exerciseLog.exerciseName)
                    .font(AleoTheme.headlineFont)
                    .foregroundStyle(AleoTheme.textPrimary)

                let completedSets = exerciseLog.sets.filter { $0.isCompleted }

                ForEach(completedSets.sorted(by: { $0.orderIndex < $1.orderIndex })) { set in
                    HStack {
                        Text("Set \(set.orderIndex + 1)")
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textSecondary)
                            .frame(width: 50, alignment: .leading)

                        if let weight = set.weight, let reps = set.completedReps {
                            Text("\(Int(weight)) \(set.weightUnit) × \(reps) reps")
                                .font(AleoTheme.subheadlineFont)
                                .foregroundStyle(AleoTheme.textPrimary)
                        } else if let reps = set.completedReps {
                            Text("\(reps) reps")
                                .font(AleoTheme.subheadlineFont)
                                .foregroundStyle(AleoTheme.textPrimary)
                        }

                        Spacer()

                        if let rir = set.rir {
                            Text("RiR: \(rir)")
                                .font(AleoTheme.captionFont)
                                .foregroundStyle(AleoTheme.primaryOrange)
                        }
                    }
                }

                let totalVolume = completedSets.reduce(0.0) { sum, set in
                    sum + (set.weight ?? 0) * Double(set.completedReps ?? 0)
                }

                if totalVolume > 0 {
                    Divider()
                        .background(AleoTheme.surfaceElevated)

                    Text("Total Volume: \(Int(totalVolume)) \(session.volumeUnit)")
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textSecondary)
                }
            }
        }
    }

    // MARK: - Actions Section

    private var actionsSection: some View {
        VStack(spacing: AleoTheme.spacingMD) {
            Button {
                editedDurationMinutes = Double(max(1, session.totalDurationSeconds / 60))
                showDurationEditor = true
            } label: {
                HStack {
                    Image(systemName: "clock")
                    Text("Edit Duration")
                }
                .font(AleoTheme.headlineFont)
                .foregroundStyle(AleoTheme.textPrimary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, AleoTheme.spacingMD)
                .background(AleoTheme.surfaceElevated)
                .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))
            }

            Button {
                showSaveTemplate = true
            } label: {
                HStack {
                    Image(systemName: "bookmark.fill")
                    Text("Save as Template")
                }
                .font(AleoTheme.headlineFont)
                .foregroundStyle(AleoTheme.textPrimary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, AleoTheme.spacingMD)
                .background(AleoTheme.surfaceElevated)
                .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))
            }

            Button {
                dismiss()
            } label: {
                Text("Done")
                    .font(AleoTheme.headlineFont)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AleoTheme.spacingMD)
                    .background(AleoTheme.primaryOrange)
                    .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))
            }
        }
    }

    // MARK: - Helpers

    private func calculatePersonalRecords() -> [String] {
        // Fetch all previous completed sessions once
        let descriptor = FetchDescriptor<WorkoutSession>()
        guard let allSessions = try? modelContext.fetch(descriptor) else { return [] }
        let previousSessions = allSessions.filter { $0.status == .completed && $0.id != session.id }

        var prs: [String] = []

        for exerciseLog in session.exerciseLogs {
            // Find the max weight in non-warmup, completed sets for this exercise in the current session
            let currentMaxSet = exerciseLog.sets
                .filter { $0.isCompleted && $0.type != .warmup }
                .compactMap { set -> (weight: Double, unit: String)? in
                    guard let w = set.weight, w > 0 else { return nil }
                    return (w, set.weightUnit)
                }
                .max(by: { $0.weight < $1.weight })

            guard let currentBest = currentMaxSet else { continue }

            // Find the historical max weight for this exercise across all previous sessions
            var historicalMax: Double = 0
            for prevSession in previousSessions {
                for prevExerciseLog in prevSession.exerciseLogs {
                    guard prevExerciseLog.exerciseId == exerciseLog.exerciseId else { continue }
                    for set in prevExerciseLog.sets where set.isCompleted && set.type != .warmup {
                        if let w = set.weight, w > historicalMax {
                            historicalMax = w
                        }
                    }
                }
            }

            // It's a PR if current session max exceeds all previous maxes
            if currentBest.weight > historicalMax {
                prs.append("\(exerciseLog.exerciseName): \(Int(currentBest.weight)) \(currentBest.unit)")
            }
        }

        return prs
    }

    private func formatDuration(seconds: Int) -> String {
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60

        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }

    private var durationEditorSheet: some View {
        NavigationStack {
            ZStack {
                AleoTheme.background
                    .ignoresSafeArea()

                VStack(spacing: AleoTheme.spacingLG) {
                    Text("Edit Completed Duration")
                        .font(AleoTheme.titleFont)
                        .foregroundStyle(AleoTheme.textPrimary)

                    Text("\(Int(editedDurationMinutes)) minutes")
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .foregroundStyle(AleoTheme.primaryOrange)

                    Slider(value: $editedDurationMinutes, in: 1...240, step: 1)
                        .tint(AleoTheme.primaryOrange)

                    Text("Use this if you paused outside the app or forgot to finish immediately.")
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textSecondary)
                        .multilineTextAlignment(.center)

                    Spacer()

                    Button {
                        session.totalDurationSeconds = Int(editedDurationMinutes) * 60
                        // Recalculate calories using METs formula
                        let durationHours = editedDurationMinutes / 60.0
                        let strengthTrainingMET = 6.0
                        let prefsDescriptor = FetchDescriptor<UserPreferences>()
                        let bodyWeightKg = (try? modelContext.fetch(prefsDescriptor).first?.bodyWeightKg) ?? 70.0
                        session.estimatedCalories = strengthTrainingMET * bodyWeightKg * durationHours
                        modelContext.saveQuietly()
                        showDurationEditor = false
                    } label: {
                        Text("Save")
                            .font(AleoTheme.headlineFont)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, AleoTheme.spacingMD)
                            .background(AleoTheme.primaryOrange)
                            .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))
                    }
                }
                .padding(AleoTheme.spacingLG)
            }
            .navigationTitle("Duration")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        showDurationEditor = false
                    }
                    .foregroundStyle(AleoTheme.textSecondary)
                }
            }
        }
    }
}
