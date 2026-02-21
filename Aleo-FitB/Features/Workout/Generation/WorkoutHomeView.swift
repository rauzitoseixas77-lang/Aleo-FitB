import SwiftUI
import SwiftData

struct WorkoutHomeView: View {
    @Environment(AppContainer.self) private var container
    @State private var viewModel: WorkoutHomeViewModel?
    @State private var showOverflowMenu = false
    @State private var showSavedWorkouts = false
    @State private var showExerciseLibrary = false
    @State private var showExerciseDetail = false
    @State private var selectedExerciseIndex: Int = 0

    var body: some View {
        NavigationStack {
            ZStack {
                AleoTheme.background
                    .ignoresSafeArea()

                if let vm = viewModel {
                    if vm.isLoading {
                        loadingView
                    } else if let draft = vm.currentDraft {
                        workoutContentView(draft: draft, viewModel: vm)
                    } else if let error = vm.errorMessage {
                        errorView(message: error)
                    } else {
                        emptyView
                    }
                }
            }
            .navigationTitle("Workout")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSavedWorkouts = true
                    } label: {
                        Image(systemName: "bookmark.fill")
                            .foregroundStyle(AleoTheme.textSecondary)
                    }
                }
            }
            .task {
                if viewModel == nil {
                    let vm = WorkoutHomeViewModel(container: container)
                    viewModel = vm
                    await vm.loadNextWorkout()
                }
            }
            .sheet(isPresented: $showSavedWorkouts) {
                NavigationStack {
                    SavedWorkoutsView(onLoadWorkout: { workout, mode in
                        viewModel?.loadSavedWorkout(workout, mode: mode)
                        showSavedWorkouts = false
                    })
                }
            }
            .sheet(isPresented: $showExerciseLibrary) {
                if let vm = viewModel {
                    NavigationStack {
                        ExerciseLibraryView(onAddExercise: { exercise in
                            vm.addExerciseFromLibrary(exercise)
                            showExerciseLibrary = false
                        })
                    }
                }
            }
            .sheet(isPresented: $showExerciseDetail) {
                if let draft = viewModel?.currentDraft, selectedExerciseIndex < draft.exercises.count {
                    NavigationStack {
                        ExerciseDetailEditView(
                            mode: .draft(
                                exerciseIndex: selectedExerciseIndex,
                                exercise: draft.exercises[selectedExerciseIndex],
                                onSave: { updated in
                                    viewModel?.updateExerciseInDraft(at: selectedExerciseIndex, updatedExercise: updated)
                                }
                            )
                        )
                    }
                }
            }
            .confirmationDialog("Workout Options", isPresented: $showOverflowMenu, titleVisibility: .visible) {
                Button("Saved Workouts") {
                    showSavedWorkouts = true
                }
                Button("Cancel", role: .cancel) { }
            }
        }
    }

    // MARK: - Workout Content

    @ViewBuilder
    private func workoutContentView(draft: WorkoutDraft, viewModel: WorkoutHomeViewModel) -> some View {
        ScrollView {
            VStack(spacing: AleoTheme.spacingLG) {
                headerSection(draft: draft, viewModel: viewModel)

                analysisSection(viewModel: viewModel)

                targetMusclesSection(muscles: draft.targetMuscles)

                exerciseListSection(exercises: draft.exercises)

                startButtonSection
            }
            .padding(AleoTheme.spacingMD)
        }
    }

    // MARK: - Header

    private func headerSection(draft: WorkoutDraft, viewModel: WorkoutHomeViewModel) -> some View {
        VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
            HStack {
                VStack(alignment: .leading, spacing: AleoTheme.spacingXS) {
                    Text(draft.name)
                        .font(AleoTheme.titleFont)
                        .foregroundStyle(AleoTheme.textPrimary)

                    Text("\(draft.estimatedDurationMinutes) min \u{2022} \(draft.exercises.count) exercises")
                        .font(AleoTheme.subheadlineFont)
                        .foregroundStyle(AleoTheme.textSecondary)
                }

                Spacer()

                HStack(spacing: AleoTheme.spacingSM) {
                    Button {
                        showExerciseLibrary = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.title3)
                            .foregroundStyle(AleoTheme.secondaryTeal)
                            .padding(AleoTheme.spacingSM)
                            .background(AleoTheme.surfaceElevated)
                            .clipShape(Circle())
                    }

                    // Next Workout button (cycles A→B→C)
                    Button {
                        Task {
                            await viewModel.cycleToNextWorkout()
                        }
                    } label: {
                        Image(systemName: "forward.fill")
                            .font(.title3)
                            .foregroundStyle(AleoTheme.primaryOrange)
                            .padding(AleoTheme.spacingSM)
                            .background(AleoTheme.surfaceElevated)
                            .clipShape(Circle())
                    }

                    Button {
                        showOverflowMenu.toggle()
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.title3)
                            .foregroundStyle(AleoTheme.textSecondary)
                            .padding(AleoTheme.spacingSM)
                            .background(AleoTheme.surfaceElevated)
                            .clipShape(Circle())
                    }
                }
            }
        }
    }

    // MARK: - Target Muscles

    private func analysisSection(viewModel: WorkoutHomeViewModel) -> some View {
        Group {
            if let analysis = viewModel.workoutAnalysis, !analysis.isEmpty {
                VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
                    Text("Why This Workout")
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(AleoTheme.textPrimary)

                    AleoCard {
                        Text(analysis)
                            .font(AleoTheme.bodyFont)
                            .foregroundStyle(AleoTheme.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
        }
    }

    private func targetMusclesSection(muscles: [MuscleGroup]) -> some View {
        VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
            Text("Target Muscles")
                .font(AleoTheme.headlineFont)
                .foregroundStyle(AleoTheme.textPrimary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AleoTheme.spacingSM) {
                    ForEach(muscles) { muscle in
                        MuscleChip(
                            name: muscle.displayName,
                            color: AleoTheme.primaryOrange
                        )
                    }
                }
            }
        }
    }

    // MARK: - Exercise List

    private func exerciseListSection(exercises: [WorkoutDraft.DraftExercise]) -> some View {
        VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
            Text("Exercises")
                .font(AleoTheme.headlineFont)
                .foregroundStyle(AleoTheme.textPrimary)

            VStack(spacing: AleoTheme.spacingSM) {
                ForEach(Array(exercises.enumerated()), id: \.offset) { index, exercise in
                    exerciseRow(exercise: exercise, index: index)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedExerciseIndex = index
                            showExerciseDetail = true
                        }
                }
            }
        }
    }

    private func exerciseRow(exercise: WorkoutDraft.DraftExercise, index: Int) -> some View {
        AleoCard {
            HStack(spacing: AleoTheme.spacingMD) {
                // Exercise number badge
                ZStack {
                    Circle()
                        .fill(AleoTheme.surfaceElevated)
                        .frame(width: 40, height: 40)
                    Text("\(index + 1)")
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(AleoTheme.primaryOrange)
                }

                VStack(alignment: .leading, spacing: AleoTheme.spacingXS) {
                    Text(exercise.exerciseName)
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(AleoTheme.textPrimary)

                    HStack(spacing: AleoTheme.spacingXS) {
                        // Methodology badge
                        if let badge = methodologyBadge(for: exercise) {
                            Text(badge.label)
                                .font(AleoTheme.captionFont)
                                .foregroundStyle(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(badge.color)
                                .clipShape(Capsule())
                        }

                        Text(formatSetsReps(exercise: exercise))
                            .font(AleoTheme.subheadlineFont)
                            .foregroundStyle(AleoTheme.textSecondary)
                    }

                    // Exercise notes/tip
                    if !exercise.notes.isEmpty {
                        Text(exercise.notes)
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textTertiary)
                            .lineLimit(2)
                    }
                }

                Spacer()

                // Delete button
                Button {
                    viewModel?.removeExerciseFromDraft(at: index)
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(AleoTheme.textTertiary)
                }

                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundStyle(AleoTheme.textTertiary)
            }
        }
    }

    private struct MethodologyBadge {
        let label: String
        let color: Color
    }

    private func methodologyBadge(for exercise: WorkoutDraft.DraftExercise) -> MethodologyBadge? {
        guard let firstSet = exercise.sets.first else { return nil }
        switch firstSet.type {
        case .restPause:
            return MethodologyBadge(label: "RP", color: AleoTheme.destructive)
        case .widowmaker:
            return MethodologyBadge(label: "WM", color: .purple)
        default:
            return nil
        }
    }

    private func formatSetsReps(exercise: WorkoutDraft.DraftExercise) -> String {
        guard let firstSet = exercise.sets.first else { return "" }

        switch firstSet.type {
        case .restPause:
            let totalTarget = exercise.sets.count * (firstSet.targetReps ?? 0)
            return "\(exercise.sets.count) mini-sets \u{2022} \(totalTarget)+ total reps"
        case .widowmaker:
            return "1\u{00D7}\(firstSet.targetReps ?? 20) all-out"
        default:
            let setCount = exercise.sets.count
            if let reps = firstSet.targetReps {
                return "\(setCount)\u{00D7}\(reps)"
            }
            return "\(setCount) sets"
        }
    }

    // MARK: - Start Button

    @ViewBuilder
    private var startButtonSection: some View {
        NavigationLink {
            if let draft = viewModel?.currentDraft {
                ActiveSessionView(draft: draft, container: container)
            }
        } label: {
            Text("Start Workout")
                .font(AleoTheme.headlineFont)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, AleoTheme.spacingMD)
                .background(AleoTheme.primaryOrange)
                .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))
        }
        .padding(.top, AleoTheme.spacingSM)
    }

    // MARK: - Loading / Error States

    private var loadingView: some View {
        VStack(spacing: AleoTheme.spacingLG) {
            ProgressView()
                .tint(AleoTheme.primaryOrange)
                .scaleEffect(1.5)

            Text("Loading your workout...")
                .font(AleoTheme.headlineFont)
                .foregroundStyle(AleoTheme.textSecondary)
        }
    }

    private func errorView(message: String) -> some View {
        VStack(spacing: AleoTheme.spacingLG) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 48))
                .foregroundStyle(AleoTheme.destructive)

            Text(message)
                .font(AleoTheme.bodyFont)
                .foregroundStyle(AleoTheme.textSecondary)
                .multilineTextAlignment(.center)

            if let vm = viewModel {
                Button {
                    Task {
                        await vm.loadNextWorkout()
                    }
                } label: {
                    Text("Try Again")
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(.white)
                        .padding(.horizontal, AleoTheme.spacingLG)
                        .padding(.vertical, AleoTheme.spacingSM)
                        .background(AleoTheme.primaryOrange)
                        .clipShape(Capsule())
                }
            }
        }
        .padding(AleoTheme.spacingLG)
    }

    private var emptyView: some View {
        VStack(spacing: AleoTheme.spacingLG) {
            Image(systemName: "figure.strengthtraining.traditional")
                .font(.system(size: 64))
                .foregroundStyle(AleoTheme.primaryOrange)

            Text("No workout available")
                .font(AleoTheme.headlineFont)
                .foregroundStyle(AleoTheme.textPrimary)

            if let vm = viewModel {
                Button {
                    Task {
                        await vm.loadNextWorkout()
                    }
                } label: {
                    Text("Load Workout")
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(.white)
                        .padding(.horizontal, AleoTheme.spacingLG)
                        .padding(.vertical, AleoTheme.spacingSM)
                        .background(AleoTheme.primaryOrange)
                        .clipShape(Capsule())
                }
            }
        }
        .padding(AleoTheme.spacingLG)
    }
}
