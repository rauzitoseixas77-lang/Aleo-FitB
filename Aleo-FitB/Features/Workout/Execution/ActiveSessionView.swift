import SwiftUI

struct ActiveSessionView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ActiveSessionViewModel
    @State private var showFinishConfirmation = false
    @State private var showCancelConfirmation = false
    @State private var navigateToSummary = false
    @State private var showDurationEditor = false
    @State private var targetDurationMinutes: Double = 60
    @State private var showAddExerciseSheet = false
    @State private var showDeleteExerciseConfirmation = false

    init(draft: WorkoutDraft, container: AppContainer) {
        _viewModel = State(initialValue: ActiveSessionViewModel(draft: draft, container: container))
    }

    var body: some View {
        ZStack {
            AleoTheme.background
                .ignoresSafeArea()

            if viewModel.session.status == .completed {
                // Navigate to summary
                Color.clear
                    .onAppear {
                        navigateToSummary = true
                    }
            } else if viewModel.isPaused {
                pausedView
            } else {
                activeWorkoutView
            }
        }
        .navigationTitle(viewModel.session.name)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    showCancelConfirmation = true
                } label: {
                    Image(systemName: "xmark")
                        .foregroundStyle(AleoTheme.textSecondary)
                }
            }

            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {
                    showAddExerciseSheet = true
                } label: {
                    Image(systemName: "plus")
                        .foregroundStyle(AleoTheme.secondaryTeal)
                }

                Button {
                    targetDurationMinutes = Double(viewModel.session.targetDurationMinutes)
                    showDurationEditor = true
                } label: {
                    Image(systemName: "clock")
                        .foregroundStyle(AleoTheme.textSecondary)
                }

                Button {
                    if viewModel.isPaused {
                        viewModel.resumeWorkout()
                    } else {
                        viewModel.pauseWorkout()
                    }
                } label: {
                    Image(systemName: viewModel.isPaused ? "play.fill" : "pause.fill")
                        .foregroundStyle(AleoTheme.primaryOrange)
                }
            }
        }
        .confirmationDialog("Finish Workout", isPresented: $showFinishConfirmation) {
            Button("Finish Workout") {
                viewModel.finishWorkout()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Complete your workout and save your progress?")
        }
        .confirmationDialog("Cancel Workout", isPresented: $showCancelConfirmation) {
            Button("Cancel Workout", role: .destructive) {
                viewModel.cancelWorkout()
                dismiss()
            }
            Button("Keep Going", role: .cancel) {}
        } message: {
            Text("Are you sure you want to cancel? Your progress will not be saved.")
        }
        .navigationDestination(isPresented: $navigateToSummary) {
            WorkoutSummaryView(session: viewModel.session)
        }
        .sheet(isPresented: $viewModel.isShowingRirPrompt) {
            rirPromptSheet
        }
        .sheet(isPresented: $showDurationEditor) {
            durationEditorSheet
        }
        .sheet(isPresented: $showAddExerciseSheet) {
            NavigationStack {
                ExerciseLibraryView(onAddExercise: { exercise in
                    viewModel.addExerciseDuringSession(exercise)
                    showAddExerciseSheet = false
                })
            }
        }
        .confirmationDialog("Remove Exercise", isPresented: $showDeleteExerciseConfirmation) {
            Button("Remove Exercise", role: .destructive) {
                viewModel.removeExerciseDuringSession(at: viewModel.currentExerciseIndex)
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Remove \(viewModel.currentExercise?.exerciseName ?? "this exercise") from the workout?")
        }
        .overlay {
            if viewModel.isRestTimerActive {
                restTimerOverlay
            }
        }
        .alert(
            "Save Error",
            isPresented: Binding(
                get: { viewModel.persistenceErrorMessage != nil },
                set: { isPresented in
                    if !isPresented {
                        viewModel.clearPersistenceError()
                    }
                }
            )
        ) {
            Button("OK", role: .cancel) {
                viewModel.clearPersistenceError()
            }
        } message: {
            Text(viewModel.persistenceErrorMessage ?? "A persistence error occurred.")
        }
    }

    // MARK: - Active Workout View

    private var activeWorkoutView: some View {
        VStack(spacing: 0) {
            // Progress Bar
            progressBar

            ScrollView {
                VStack(spacing: AleoTheme.spacingLG) {
                    // Current Exercise Info
                    if let exercise = viewModel.currentExercise {
                        currentExerciseSection(exercise: exercise)
                    }

                    // Set Input
                    if let set = viewModel.currentSet {
                        setInputSection(set: set)
                    }

                    // Navigation
                    navigationButtons

                    // Finish Button
                    finishButton
                }
                .padding(AleoTheme.spacingLG)
            }
        }
    }

    // MARK: - Progress Bar

    private var progressBar: some View {
        VStack(spacing: AleoTheme.spacingXS) {
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(AleoTheme.surface)
                        .frame(height: 6)

                    Rectangle()
                        .fill(AleoTheme.primaryOrange)
                        .frame(width: geometry.size.width * viewModel.progress, height: 6)
                }
            }
            .frame(height: 6)

            HStack {
                Text("Exercise \(viewModel.currentExerciseIndex + 1) of \(viewModel.session.exerciseLogs.count)")
                    .font(AleoTheme.captionFont)
                    .foregroundStyle(AleoTheme.textSecondary)

                Spacer()

                // Elapsed time display
                HStack(spacing: 4) {
                    Image(systemName: "timer")
                        .font(.system(size: 11))
                        .foregroundStyle(AleoTheme.primaryOrange)
                    if let target = viewModel.formattedTargetTime {
                        Text("\(viewModel.formattedElapsedTime) / \(target)")
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textSecondary)
                    } else {
                        Text(viewModel.formattedElapsedTime)
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textSecondary)
                    }
                }

                Spacer()

                Text("\(Int(viewModel.progress * 100))%")
                    .font(AleoTheme.captionFont)
                    .foregroundStyle(AleoTheme.textSecondary)
            }
            .padding(.horizontal, AleoTheme.spacingMD)
            .padding(.top, AleoTheme.spacingXS)
        }
    }

    // MARK: - Current Exercise

    private func currentExerciseSection(exercise: ExerciseLog) -> some View {
        AleoCard {
            VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
                HStack {
                    Text(exercise.exerciseName)
                        .font(AleoTheme.titleFont)
                        .foregroundStyle(AleoTheme.textPrimary)

                    Spacer()

                    if viewModel.session.exerciseLogs.count > 1 {
                        Button {
                            showDeleteExerciseConfirmation = true
                        } label: {
                            Image(systemName: "trash")
                                .font(.system(size: 16))
                                .foregroundStyle(AleoTheme.destructive)
                        }
                    }
                }

                HStack(spacing: AleoTheme.spacingSM) {
                    if let setType = viewModel.currentSet?.type {
                        switch setType {
                        case .restPause:
                            Text("RP")
                                .font(AleoTheme.captionFont)
                                .foregroundStyle(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(AleoTheme.destructive)
                                .clipShape(Capsule())
                            Text("Mini-Set \(viewModel.currentSetIndex + 1) of \(exercise.sets.count)")
                                .font(AleoTheme.headlineFont)
                                .foregroundStyle(AleoTheme.primaryOrange)
                        case .widowmaker:
                            Text("WM")
                                .font(AleoTheme.captionFont)
                                .foregroundStyle(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(.purple)
                                .clipShape(Capsule())
                            Text("Widowmaker Set")
                                .font(AleoTheme.headlineFont)
                                .foregroundStyle(AleoTheme.primaryOrange)
                        default:
                            Text("Set \(viewModel.currentSetIndex + 1) of \(exercise.sets.count)")
                                .font(AleoTheme.headlineFont)
                                .foregroundStyle(AleoTheme.primaryOrange)
                        }
                    } else {
                        Text("Set \(viewModel.currentSetIndex + 1) of \(exercise.sets.count)")
                            .font(AleoTheme.headlineFont)
                            .foregroundStyle(AleoTheme.primaryOrange)
                    }
                }

                // Muscle chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: AleoTheme.spacingXS) {
                        ForEach(exercise.targetMuscles) { muscle in
                            MuscleChip(name: muscle.displayName)
                        }
                    }
                }

                // Exercise notes
                if !exercise.notes.isEmpty {
                    Text(exercise.notes)
                        .font(AleoTheme.bodyFont)
                        .foregroundStyle(AleoTheme.textSecondary)
                        .padding(AleoTheme.spacingSM)
                        .background(AleoTheme.surfaceElevated)
                        .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusSM))
                }
            }
        }
    }

    // MARK: - Set Input

    private func setInputSection(set: SetLog) -> some View {
        AleoCard {
            VStack(spacing: AleoTheme.spacingLG) {
                // Weight Input
                if set.weight != nil {
                    VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
                        Text("Weight (\(set.weightUnit))")
                            .font(AleoTheme.subheadlineFont)
                            .foregroundStyle(AleoTheme.textSecondary)

                        HStack(spacing: AleoTheme.spacingMD) {
                            Button {
                                adjustWeight(by: -2.5)
                            } label: {
                                Image(systemName: "minus.circle.fill")
                                    .font(.title)
                                    .foregroundStyle(AleoTheme.textSecondary)
                            }

                            TextField("0", text: $viewModel.currentWeight)
                                .font(.system(size: 48, weight: .bold, design: .rounded))
                                .foregroundStyle(AleoTheme.textPrimary)
                                .multilineTextAlignment(.center)
                                .keyboardType(.decimalPad)

                            Button {
                                adjustWeight(by: 2.5)
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title)
                                    .foregroundStyle(AleoTheme.primaryOrange)
                            }
                        }
                    }
                }

                // Reps Input
                if set.targetReps != nil {
                    VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
                        Text("Reps")
                            .font(AleoTheme.subheadlineFont)
                            .foregroundStyle(AleoTheme.textSecondary)

                        HStack(spacing: AleoTheme.spacingMD) {
                            Button {
                                adjustReps(by: -1)
                            } label: {
                                Image(systemName: "minus.circle.fill")
                                    .font(.title)
                                    .foregroundStyle(AleoTheme.textSecondary)
                            }

                            TextField("0", text: $viewModel.currentReps)
                                .font(.system(size: 48, weight: .bold, design: .rounded))
                                .foregroundStyle(AleoTheme.textPrimary)
                                .multilineTextAlignment(.center)
                                .keyboardType(.numberPad)

                            Button {
                                adjustReps(by: 1)
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title)
                                    .foregroundStyle(AleoTheme.primaryOrange)
                            }
                        }
                    }
                }

                // Complete Set Button
                Button {
                    viewModel.completeCurrentSet()
                } label: {
                    Text(set.isCompleted ? "Set Completed" : "Complete Set")
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, AleoTheme.spacingMD)
                        .background(set.isCompleted ? AleoTheme.success : AleoTheme.primaryOrange)
                        .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))
                }
                .disabled(set.isCompleted)
            }
        }
    }

    // MARK: - Navigation Buttons

    private var navigationButtons: some View {
        HStack(spacing: AleoTheme.spacingMD) {
            Button {
                viewModel.goToPreviousSet()
            } label: {
                HStack {
                    Image(systemName: "chevron.left")
                    Text("Previous")
                }
                .font(AleoTheme.headlineFont)
                .foregroundStyle(AleoTheme.textPrimary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, AleoTheme.spacingSM)
                .background(AleoTheme.surfaceElevated)
                .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))
            }
            .disabled(!viewModel.canGoToPreviousSet)
            .opacity(viewModel.canGoToPreviousSet ? 1.0 : 0.5)

            Button {
                viewModel.advanceToNextSet()
            } label: {
                HStack {
                    Text("Next")
                    Image(systemName: "chevron.right")
                }
                .font(AleoTheme.headlineFont)
                .foregroundStyle(AleoTheme.textPrimary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, AleoTheme.spacingSM)
                .background(AleoTheme.surfaceElevated)
                .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))
            }
            .disabled(!viewModel.canGoToNextSet)
            .opacity(viewModel.canGoToNextSet ? 1.0 : 0.5)
        }
    }

    // MARK: - Finish Button

    private var finishButton: some View {
        Button {
            showFinishConfirmation = true
        } label: {
            Text("Finish Workout")
                .font(AleoTheme.headlineFont)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, AleoTheme.spacingMD)
                .background(AleoTheme.success)
                .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))
        }
    }

    // MARK: - Rest Timer Overlay

    private var restTimerOverlay: some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()

            RestTimerView(
                timeRemaining: viewModel.restTimeRemaining,
                onAddTime: { viewModel.addRestTime(seconds: 30) },
                onSubtractTime: { viewModel.addRestTime(seconds: -30) },
                onSkip: { viewModel.skipRest() }
            )
        }
    }

    // MARK: - RiR Prompt Sheet

    private var rirPromptSheet: some View {
        NavigationStack {
            ZStack {
                AleoTheme.background
                    .ignoresSafeArea()

                VStack(spacing: AleoTheme.spacingLG) {
                    Text("How many more reps could you have done?")
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(AleoTheme.textPrimary)
                        .multilineTextAlignment(.center)

                    Text("Reps in Reserve (RiR)")
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textSecondary)

                    // RiR Selector
                    HStack(spacing: AleoTheme.spacingSM) {
                        ForEach(0...5, id: \.self) { rir in
                            Button {
                                viewModel.selectedRir = rir
                            } label: {
                                Text("\(rir)")
                                    .font(AleoTheme.headlineFont)
                                    .foregroundStyle(viewModel.selectedRir == rir ? .white : AleoTheme.textSecondary)
                                    .frame(width: 50, height: 50)
                                    .background(viewModel.selectedRir == rir ? AleoTheme.primaryOrange : AleoTheme.surfaceElevated)
                                    .clipShape(Circle())
                            }
                        }
                    }

                    Button {
                        viewModel.submitRir()
                    } label: {
                        Text("Submit")
                            .font(AleoTheme.headlineFont)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, AleoTheme.spacingMD)
                            .background(viewModel.selectedRir != nil ? AleoTheme.primaryOrange : AleoTheme.surfaceElevated)
                            .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))
                    }
                    .disabled(viewModel.selectedRir == nil)

                    Button {
                        viewModel.skipRir()
                    } label: {
                        Text("Skip")
                            .font(AleoTheme.subheadlineFont)
                            .foregroundStyle(AleoTheme.textSecondary)
                    }
                }
                .padding(AleoTheme.spacingLG)
            }
            .navigationTitle("Rate Your Set")
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDetents([.medium])
    }

    // MARK: - Paused View

    private var pausedView: some View {
        VStack(spacing: AleoTheme.spacingLG) {
            Image(systemName: "pause.circle.fill")
                .font(.system(size: 64))
                .foregroundStyle(AleoTheme.primaryOrange)

            Text("Workout Paused")
                .font(AleoTheme.titleFont)
                .foregroundStyle(AleoTheme.textPrimary)

            Text(viewModel.formattedElapsedTime)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(AleoTheme.textSecondary)

            Button {
                viewModel.resumeWorkout()
            } label: {
                Text("Resume")
                    .font(AleoTheme.headlineFont)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AleoTheme.spacingMD)
                    .background(AleoTheme.primaryOrange)
                    .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))
            }
            .padding(.horizontal, AleoTheme.spacingLG)
        }
    }

    // MARK: - Helpers

    private var durationEditorSheet: some View {
        NavigationStack {
            ZStack {
                AleoTheme.background
                    .ignoresSafeArea()

                VStack(spacing: AleoTheme.spacingLG) {
                    Text("Adjust Workout Duration")
                        .font(AleoTheme.titleFont)
                        .foregroundStyle(AleoTheme.textPrimary)

                    Text("\(Int(targetDurationMinutes)) minutes")
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .foregroundStyle(AleoTheme.primaryOrange)

                    Slider(value: $targetDurationMinutes, in: 15...180, step: 5)
                        .tint(AleoTheme.primaryOrange)

                    Text("This updates your target duration for this workout only.")
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textSecondary)
                        .multilineTextAlignment(.center)

                    Spacer()

                    Button {
                        viewModel.updateTargetDuration(minutes: Int(targetDurationMinutes))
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

    private func adjustWeight(by amount: Double) {
        let current = Double(viewModel.currentWeight) ?? 0
        let new = max(0, current + amount)
        viewModel.currentWeight = String(format: "%.1f", new)
    }

    private func adjustReps(by amount: Int) {
        let current = Int(viewModel.currentReps) ?? 0
        let new = max(0, current + amount)
        viewModel.currentReps = "\(new)"
    }
}
