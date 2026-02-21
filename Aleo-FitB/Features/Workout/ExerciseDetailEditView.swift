import SwiftUI
import SwiftData

/// Allows viewing and editing sets/reps/weight for a single exercise.
/// Works in two modes: `draft` (pre-workout) and `session` (during active workout).
struct ExerciseDetailEditView: View {
    enum Mode {
        case draft(exerciseIndex: Int, exercise: WorkoutDraft.DraftExercise, onSave: (WorkoutDraft.DraftExercise) -> Void)
        case session(exerciseLog: ExerciseLog)
    }

    let mode: Mode

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    // Draft mode state
    @State private var editableSets: [EditableSet] = []

    var body: some View {
        ZStack {
            AleoTheme.background.ignoresSafeArea()

            ScrollView {
                VStack(spacing: AleoTheme.spacingLG) {
                    exerciseHeader

                    setsSection

                    addSetButton
                }
                .padding(AleoTheme.spacingLG)
            }
        }
        .navigationTitle("Exercise Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                if case .draft = mode {
                    Button("Save") { saveDraftChanges() }
                        .foregroundStyle(AleoTheme.primaryOrange)
                }
            }
            ToolbarItem(placement: .cancellationAction) {
                Button("Close") { dismiss() }
                    .foregroundStyle(AleoTheme.textSecondary)
            }
        }
        .onAppear { loadData() }
    }

    // MARK: - Header

    private var exerciseHeader: some View {
        AleoCard {
            VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
                Text(exerciseName)
                    .font(AleoTheme.titleFont)
                    .foregroundStyle(AleoTheme.textPrimary)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: AleoTheme.spacingXS) {
                        ForEach(primaryMuscles) { muscle in
                            MuscleChip(name: muscle.displayName)
                        }
                    }
                }

                if !notes.isEmpty {
                    Text(notes)
                        .font(AleoTheme.bodyFont)
                        .foregroundStyle(AleoTheme.textSecondary)
                }
            }
        }
    }

    // MARK: - Sets Section

    @ViewBuilder
    private var setsSection: some View {
        VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
            Text("Sets")
                .font(AleoTheme.headlineFont)
                .foregroundStyle(AleoTheme.textPrimary)

            switch mode {
            case .draft:
                draftSetsList
            case .session(let exerciseLog):
                sessionSetsList(exerciseLog: exerciseLog)
            }
        }
    }

    private var draftSetsList: some View {
        VStack(spacing: AleoTheme.spacingSM) {
            ForEach(Array(editableSets.enumerated()), id: \.element.id) { index, editableSet in
                AleoCard {
                    HStack(spacing: AleoTheme.spacingMD) {
                        // Set number
                        ZStack {
                            Circle()
                                .fill(AleoTheme.surfaceElevated)
                                .frame(width: 32, height: 32)
                            Text("\(index + 1)")
                                .font(AleoTheme.headlineFont)
                                .foregroundStyle(AleoTheme.primaryOrange)
                        }

                        // Reps stepper
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Reps")
                                .font(AleoTheme.captionFont)
                                .foregroundStyle(AleoTheme.textTertiary)
                            Stepper(value: Binding(
                                get: { editableSets[index].reps },
                                set: { editableSets[index].reps = $0 }
                            ), in: 1...50) {
                                Text("\(editableSets[index].reps)")
                                    .font(AleoTheme.headlineFont)
                                    .foregroundStyle(AleoTheme.textPrimary)
                            }
                        }
                        .frame(maxWidth: .infinity)

                        // Weight field
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Weight (\(editableSets[index].weightUnit))")
                                .font(AleoTheme.captionFont)
                                .foregroundStyle(AleoTheme.textTertiary)
                            TextField("0", text: Binding(
                                get: { editableSets[index].weightText },
                                set: { editableSets[index].weightText = $0 }
                            ))
                            .font(AleoTheme.headlineFont)
                            .foregroundStyle(AleoTheme.textPrimary)
                            .keyboardType(.decimalPad)
                            .textFieldStyle(.plain)
                            .frame(width: 60)
                        }

                        // Delete button
                        if editableSets.count > 1 {
                            Button {
                                editableSets.remove(at: index)
                            } label: {
                                Image(systemName: "minus.circle.fill")
                                    .foregroundStyle(AleoTheme.destructive)
                                    .font(.system(size: 20))
                            }
                        }
                    }
                }
            }
        }
    }

    private func sessionSetsList(exerciseLog: ExerciseLog) -> some View {
        VStack(spacing: AleoTheme.spacingSM) {
            ForEach(Array(exerciseLog.sets.enumerated()), id: \.element.id) { index, setLog in
                AleoCard {
                    HStack(spacing: AleoTheme.spacingMD) {
                        // Set number + completion
                        ZStack {
                            Circle()
                                .fill(setLog.isCompleted ? AleoTheme.success : AleoTheme.surfaceElevated)
                                .frame(width: 32, height: 32)
                            if setLog.isCompleted {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundStyle(.white)
                            } else {
                                Text("\(index + 1)")
                                    .font(AleoTheme.headlineFont)
                                    .foregroundStyle(AleoTheme.primaryOrange)
                            }
                        }

                        VStack(alignment: .leading, spacing: 2) {
                            Text("Reps")
                                .font(AleoTheme.captionFont)
                                .foregroundStyle(AleoTheme.textTertiary)
                            Text("\(setLog.completedReps ?? setLog.targetReps ?? 0)")
                                .font(AleoTheme.headlineFont)
                                .foregroundStyle(AleoTheme.textPrimary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        VStack(alignment: .leading, spacing: 2) {
                            Text("Weight")
                                .font(AleoTheme.captionFont)
                                .foregroundStyle(AleoTheme.textTertiary)
                            Text(setLog.weight.map { String(format: "%.1f %@", $0, setLog.weightUnit) } ?? "--")
                                .font(AleoTheme.headlineFont)
                                .foregroundStyle(AleoTheme.textPrimary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        if let rir = setLog.rir {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("RIR")
                                    .font(AleoTheme.captionFont)
                                    .foregroundStyle(AleoTheme.textTertiary)
                                Text("\(rir)")
                                    .font(AleoTheme.headlineFont)
                                    .foregroundStyle(AleoTheme.textPrimary)
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Add Set

    @ViewBuilder
    private var addSetButton: some View {
        if case .draft = mode {
            Button {
                let lastSet = editableSets.last
                let newSet = EditableSet(
                    reps: lastSet?.reps ?? 10,
                    weightText: lastSet?.weightText ?? "",
                    weightUnit: lastSet?.weightUnit ?? "lb",
                    type: lastSet?.type ?? .normal
                )
                editableSets.append(newSet)
            } label: {
                HStack {
                    Image(systemName: "plus.circle.fill")
                        .foregroundStyle(AleoTheme.primaryOrange)
                    Text("Add Set")
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(AleoTheme.textPrimary)
                    Spacer()
                }
                .padding(AleoTheme.spacingMD)
                .background(AleoTheme.surface)
                .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))
            }
        }
    }

    // MARK: - Data Helpers

    private var exerciseName: String {
        switch mode {
        case .draft(_, let exercise, _): return exercise.exerciseName
        case .session(let log): return log.exerciseName
        }
    }

    private var primaryMuscles: [MuscleGroup] {
        switch mode {
        case .draft(_, let exercise, _): return exercise.primaryMuscles
        case .session(let log): return log.targetMuscles
        }
    }

    private var notes: String {
        switch mode {
        case .draft(_, let exercise, _): return exercise.notes
        case .session(let log): return log.notes
        }
    }

    private func loadData() {
        if case .draft(_, let exercise, _) = mode {
            editableSets = exercise.sets.map { set in
                EditableSet(
                    reps: set.targetReps ?? 10,
                    weightText: set.weight.map { String(format: "%.1f", $0) } ?? "",
                    weightUnit: set.weightUnit,
                    type: set.type
                )
            }
        }
    }

    private func saveDraftChanges() {
        guard case .draft(_, let exercise, let onSave) = mode else { return }

        let newSets = editableSets.map { editable in
            WorkoutDraft.DraftSet(
                type: editable.type,
                targetReps: editable.reps,
                weight: Double(editable.weightText),
                weightUnit: editable.weightUnit,
                durationSeconds: nil
            )
        }

        let updated = WorkoutDraft.DraftExercise(
            exerciseId: exercise.exerciseId,
            exerciseName: exercise.exerciseName,
            primaryMuscles: exercise.primaryMuscles,
            sets: newSets,
            restSeconds: exercise.restSeconds,
            supersetGroupId: exercise.supersetGroupId,
            notes: exercise.notes
        )

        onSave(updated)
        dismiss()
    }
}

// MARK: - Editable Set Model

private struct EditableSet: Identifiable {
    let id = UUID()
    var reps: Int
    var weightText: String
    var weightUnit: String
    var type: SetType
}
