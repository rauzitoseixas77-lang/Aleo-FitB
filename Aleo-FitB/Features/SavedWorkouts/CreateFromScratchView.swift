import SwiftUI
import SwiftData

struct CreateFromScratchView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(AppContainer.self) private var container

    @Query private var exercises: [Exercise]
    @Query private var preferences: [UserPreferences]

    private var userPrefs: UserPreferences? { preferences.first }

    @State private var workoutName: String = ""
    @State private var selectedExercises: [WorkoutExerciseConfig] = []
    @State private var searchText: String = ""
    @State private var showingExercisePicker: Bool = false
    @State private var estimatedDuration: Int = 60
    @State private var selectedGoal: TrainingGoal = .hypertrophy

    private var filteredExercises: [Exercise] {
        exercises.filter { exercise in
            searchText.isEmpty || exercise.name.localizedCaseInsensitiveContains(searchText)
        }
    }

    private var canStartWorkout: Bool {
        !selectedExercises.isEmpty && !workoutName.isEmpty
    }

    var body: some View {
        ZStack {
            AleoTheme.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header with Save Button
                HStack {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundStyle(AleoTheme.textSecondary)

                    Spacer()

                    Text("Create Workout")
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(AleoTheme.textPrimary)

                    Spacer()

                    Button("Save") {
                        saveWorkout()
                    }
                    .foregroundStyle(canStartWorkout ? AleoTheme.primaryOrange : AleoTheme.textTertiary)
                    .disabled(!canStartWorkout)
                }
                .padding(AleoTheme.spacingLG)

                ScrollView {
                    VStack(spacing: AleoTheme.spacingLG) {
                        // Workout Name
                        AleoCard {
                            VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
                                Text("Workout Name")
                                    .font(AleoTheme.captionFont)
                                    .foregroundStyle(AleoTheme.textSecondary)
                                    .textCase(.uppercase)

                                TextField("e.g., Chest & Triceps", text: $workoutName)
                                    .font(AleoTheme.headlineFont)
                                    .foregroundStyle(AleoTheme.textPrimary)
                                    .textFieldStyle(.plain)
                            }
                        }

                        // Workout Settings
                        AleoCard {
                            VStack(spacing: AleoTheme.spacingMD) {
                                HStack {
                                    Text("Goal")
                                        .font(AleoTheme.bodyFont)
                                        .foregroundStyle(AleoTheme.textPrimary)
                                    Spacer()
                                }

                                Picker("", selection: $selectedGoal) {
                                    ForEach(TrainingGoal.allCases) { goal in
                                        Text(goal.displayName).tag(goal)
                                    }
                                }
                                .pickerStyle(.segmented)
                            }
                        }

                        // Add Exercise Button
                        Button {
                            showingExercisePicker = true
                        } label: {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                    .foregroundStyle(AleoTheme.primaryOrange)
                                    .font(.system(size: 24))

                                Text("Add Exercise")
                                    .font(AleoTheme.headlineFont)
                                    .foregroundStyle(AleoTheme.textPrimary)

                                Spacer()
                            }
                            .padding(AleoTheme.spacingMD)
                            .background(AleoTheme.surface)
                            .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))
                        }

                        // Selected Exercises List
                        if !selectedExercises.isEmpty {
                            VStack(spacing: AleoTheme.spacingMD) {
                                ForEach(Array(selectedExercises.enumerated()), id: \.element.id) { index, config in
                                    ExerciseConfigCard(
                                        config: config,
                                        onUpdate: { updated in
                                            selectedExercises[index] = updated
                                        },
                                        onRemove: {
                                            selectedExercises.remove(at: index)
                                        }
                                    )
                                }
                            }
                        } else {
                            AleoCard {
                                VStack(spacing: AleoTheme.spacingMD) {
                                    Image(systemName: "figure.strengthtraining.traditional")
                                        .font(.system(size: 40))
                                        .foregroundStyle(AleoTheme.textTertiary)

                                    Text("No exercises added yet")
                                        .font(AleoTheme.bodyFont)
                                        .foregroundStyle(AleoTheme.textSecondary)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, AleoTheme.spacingLG)
                            }
                        }

                        // Start Workout Button
                        if canStartWorkout {
                            VStack(spacing: AleoTheme.spacingSM) {
                                AleoButton("Start Workout", style: .primary) {
                                    startWorkout()
                                }

                                Text("Est. \(estimatedDuration) min • \(selectedExercises.count) exercises")
                                    .font(AleoTheme.captionFont)
                                    .foregroundStyle(AleoTheme.textSecondary)
                            }
                        }
                    }
                    .padding(AleoTheme.spacingLG)
                }
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showingExercisePicker) {
            ExercisePickerSheet(
                exercises: exercises,
                onSelect: { exercise in
                    addExercise(exercise)
                }
            )
        }
    }

    private func addExercise(_ exercise: Exercise) {
        let config = WorkoutExerciseConfig(
            id: UUID().uuidString,
            exercise: exercise,
            sets: 3,
            reps: 10,
            weight: 0,
            weightUnit: userPrefs?.weightUnit.rawValue ?? "lb"
        )
        selectedExercises.append(config)
        showingExercisePicker = false

        // Update estimated duration (roughly 5 min per exercise)
        estimatedDuration = selectedExercises.count * 5
    }

    private func saveWorkout() {
        let savedExercises = selectedExercises.map { config in
            SavedExercise(
                exerciseId: config.exercise.id,
                exerciseName: config.exercise.name,
                sets: config.sets,
                reps: config.reps,
                weight: config.weight,
                weightUnit: config.weightUnit,
                restSeconds: 90
            )
        }

        let targetMuscles = Set(selectedExercises.flatMap { $0.exercise.primaryMuscles })

        let workout = SavedWorkout(
            name: workoutName,
            exercises: savedExercises,
            targetMuscles: Array(targetMuscles),
            estimatedDurationMinutes: estimatedDuration,
            goal: selectedGoal,
            isOnDemand: false
        )

        modelContext.insert(workout)
        modelContext.saveQuietly()
        dismiss()
    }

    private func startWorkout() {
        saveWorkout()
        // TODO: Navigate to active workout session
        print("Starting workout: \(workoutName)")
    }
}

// MARK: - Supporting Types & Views

struct WorkoutExerciseConfig: Identifiable {
    let id: String
    let exercise: Exercise
    var sets: Int
    var reps: Int
    var weight: Double
    var weightUnit: String
}

struct ExerciseConfigCard: View {
    let config: WorkoutExerciseConfig
    let onUpdate: (WorkoutExerciseConfig) -> Void
    let onRemove: () -> Void

    @State private var sets: Int
    @State private var reps: Int
    @State private var weight: String

    init(config: WorkoutExerciseConfig, onUpdate: @escaping (WorkoutExerciseConfig) -> Void, onRemove: @escaping () -> Void) {
        self.config = config
        self.onUpdate = onUpdate
        self.onRemove = onRemove
        self._sets = State(initialValue: config.sets)
        self._reps = State(initialValue: config.reps)
        self._weight = State(initialValue: String(format: "%.1f", config.weight))
    }

    var body: some View {
        AleoCard {
            VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
                HStack {
                    VStack(alignment: .leading, spacing: AleoTheme.spacingXS) {
                        Text(config.exercise.name)
                            .font(AleoTheme.headlineFont)
                            .foregroundStyle(AleoTheme.textPrimary)

                        Text(config.exercise.equipment.displayName)
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textSecondary)
                    }

                    Spacer()

                    Button(action: onRemove) {
                        Image(systemName: "trash")
                            .foregroundStyle(AleoTheme.destructive)
                            .font(.system(size: 18))
                    }
                }

                Divider()
                    .background(AleoTheme.surfaceElevated)

                // Configuration Controls
                HStack(spacing: AleoTheme.spacingLG) {
                    // Sets
                    VStack(alignment: .leading, spacing: AleoTheme.spacingXS) {
                        Text("Sets")
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textTertiary)

                        Stepper(value: $sets, in: 1...10) {
                            Text("\(sets)")
                                .font(AleoTheme.headlineFont)
                                .foregroundStyle(AleoTheme.textPrimary)
                        }
                        .onChange(of: sets) { _, newValue in
                            var updated = config
                            updated.sets = newValue
                            onUpdate(updated)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    // Reps
                    VStack(alignment: .leading, spacing: AleoTheme.spacingXS) {
                        Text("Reps")
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textTertiary)

                        Stepper(value: $reps, in: 1...50) {
                            Text("\(reps)")
                                .font(AleoTheme.headlineFont)
                                .foregroundStyle(AleoTheme.textPrimary)
                        }
                        .onChange(of: reps) { _, newValue in
                            var updated = config
                            updated.reps = newValue
                            onUpdate(updated)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    // Weight
                    VStack(alignment: .leading, spacing: AleoTheme.spacingXS) {
                        Text("Weight (\(config.weightUnit))")
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textTertiary)

                        TextField("0", text: $weight)
                            .font(AleoTheme.headlineFont)
                            .foregroundStyle(AleoTheme.textPrimary)
                            .keyboardType(.decimalPad)
                            .textFieldStyle(.plain)
                            .frame(width: 60)
                            .onChange(of: weight) { _, newValue in
                                if let weightValue = Double(newValue) {
                                    var updated = config
                                    updated.weight = weightValue
                                    onUpdate(updated)
                                }
                            }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }
}

struct ExercisePickerSheet: View {
    let exercises: [Exercise]
    let onSelect: (Exercise) -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var searchText: String = ""
    @State private var selectedMuscle: MuscleGroup?
    @State private var selectedEquipment: ExerciseEquipment?

    private var filteredExercises: [Exercise] {
        exercises.filter { exercise in
            let matchesSearch = searchText.isEmpty || exercise.name.localizedCaseInsensitiveContains(searchText)
            let matchesMuscle = selectedMuscle.map { exercise.primaryMuscles.contains($0) } ?? true
            let matchesEquipment = selectedEquipment == nil || exercise.equipment == selectedEquipment
            return matchesSearch && matchesMuscle && matchesEquipment
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AleoTheme.background
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Search Bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(AleoTheme.textTertiary)
                        TextField("Search exercises", text: $searchText)
                            .foregroundStyle(AleoTheme.textPrimary)
                    }
                    .padding(AleoTheme.spacingMD)
                    .background(AleoTheme.surface)
                    .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))
                    .padding(AleoTheme.spacingLG)

                    // Filters
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: AleoTheme.spacingSM) {
                            FilterChip(
                                label: "All Muscles",
                                isSelected: selectedMuscle == nil,
                                action: { selectedMuscle = nil }
                            )

                            ForEach(MuscleGroup.allCases.prefix(8)) { muscle in
                                FilterChip(
                                    label: muscle.displayName,
                                    isSelected: selectedMuscle == muscle,
                                    action: { selectedMuscle = muscle }
                                )
                            }
                        }
                        .padding(.horizontal, AleoTheme.spacingLG)
                    }
                    .padding(.bottom, AleoTheme.spacingMD)

                    // Exercise List
                    ScrollView {
                        LazyVStack(spacing: AleoTheme.spacingSM) {
                            ForEach(filteredExercises) { exercise in
                                Button {
                                    onSelect(exercise)
                                } label: {
                                    ExercisePickerRow(exercise: exercise)
                                }
                            }
                        }
                        .padding(AleoTheme.spacingLG)
                    }
                }
            }
            .navigationTitle("Add Exercise")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct ExercisePickerRow: View {
    let exercise: Exercise

    var body: some View {
        AleoCard {
            HStack {
                VStack(alignment: .leading, spacing: AleoTheme.spacingXS) {
                    Text(exercise.name)
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(AleoTheme.textPrimary)

                    HStack(spacing: AleoTheme.spacingSM) {
                        Text(exercise.equipment.displayName)
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textSecondary)

                        ForEach(exercise.primaryMuscles.prefix(2), id: \.self) { muscle in
                            Text(muscle.displayName)
                                .font(AleoTheme.captionFont)
                                .foregroundStyle(AleoTheme.textTertiary)
                        }
                    }
                }

                Spacer()

                Image(systemName: "plus.circle")
                    .foregroundStyle(AleoTheme.primaryOrange)
                    .font(.system(size: 24))
            }
        }
    }
}
