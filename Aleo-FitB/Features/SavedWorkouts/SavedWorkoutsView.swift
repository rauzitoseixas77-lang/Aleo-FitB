import SwiftUI
import SwiftData

struct SavedWorkoutsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(AppContainer.self) private var container

    @Query(sort: \SavedWorkout.createdAt, order: .reverse) private var allSavedWorkouts: [SavedWorkout]

    @State private var selectedTab: WorkoutTab = .mySaves
    @State private var showingLoadOptions: Bool = false
    @State private var selectedWorkout: SavedWorkout?
    @State private var searchText: String = ""
    @State private var selectedSplitFilter: TrainingSplit?
    @State private var selectedGoalFilter: TrainingGoal?
    @State private var maxDurationFilter: Int = 120

    var onLoadWorkout: ((SavedWorkout, SavedWorkoutLoadMode) -> Void)?

    enum WorkoutTab: String, CaseIterable {
        case mySaves = "My Saves"
        case onDemand = "On-Demand"
    }

    private var filteredWorkouts: [SavedWorkout] {
        allSavedWorkouts.filter { workout in
            switch selectedTab {
            case .mySaves:
                guard !workout.isOnDemand else { return false }
                return searchText.isEmpty || workout.name.localizedCaseInsensitiveContains(searchText)
            case .onDemand:
                guard workout.isOnDemand else { return false }
                let matchesSearch = searchText.isEmpty || workout.name.localizedCaseInsensitiveContains(searchText)
                let matchesSplit = selectedSplitFilter == nil || workout.splitType == selectedSplitFilter
                let matchesGoal = selectedGoalFilter == nil || workout.goal == selectedGoalFilter
                let matchesDuration = workout.estimatedDurationMinutes <= maxDurationFilter
                return matchesSearch && matchesSplit && matchesGoal && matchesDuration
            }
        }
    }

    var body: some View {
        ZStack {
            AleoTheme.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                VStack(alignment: .leading, spacing: AleoTheme.spacingLG) {
                    HStack {
                        Text("Saved Workouts")
                            .font(AleoTheme.titleFont)
                            .foregroundStyle(AleoTheme.textPrimary)

                        Spacer()

                        NavigationLink {
                            CreateFromScratchView()
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .foregroundStyle(AleoTheme.primaryOrange)
                                .font(.system(size: 28))
                        }

                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(AleoTheme.textSecondary)
                                .font(.system(size: 28))
                        }
                    }

                    // Tab Picker
                    Picker("Workouts", selection: $selectedTab) {
                        ForEach(WorkoutTab.allCases, id: \.self) { tab in
                            Text(tab.rawValue).tag(tab)
                        }
                    }
                    .pickerStyle(.segmented)

                    searchAndFilters
                }
                .padding(.horizontal, AleoTheme.spacingLG)
                .padding(.top, AleoTheme.spacingLG)

                // Workout List
                if filteredWorkouts.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        LazyVStack(spacing: AleoTheme.spacingMD) {
                            ForEach(filteredWorkouts) { workout in
                                SavedWorkoutCard(workout: workout) {
                                    selectedWorkout = workout
                                    showingLoadOptions = true
                                }
                            }
                        }
                        .padding(AleoTheme.spacingLG)
                    }
                }
            }
        }
        .sheet(isPresented: $showingLoadOptions) {
            if let workout = selectedWorkout {
                LoadWorkoutOptionsSheet(workout: workout) { mode in
                    loadWorkout(workout, mode: mode)
                }
                .presentationDetents([.medium])
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: AleoTheme.spacingLG) {
            Spacer()

            Image(systemName: selectedTab == .mySaves ? "bookmark.slash" : "sparkles")
                .font(.system(size: 60))
                .foregroundStyle(AleoTheme.textTertiary)

            VStack(spacing: AleoTheme.spacingSM) {
                Text(selectedTab == .mySaves ? "No Saved Workouts" : "No On-Demand Workouts")
                    .font(AleoTheme.headlineFont)
                    .foregroundStyle(AleoTheme.textPrimary)

                Text(selectedTab == .mySaves ? "Save your favorite workouts to quickly access them later" : "Curated workout templates will appear here")
                    .font(AleoTheme.bodyFont)
                    .foregroundStyle(AleoTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, AleoTheme.spacingXL)
            }

            if selectedTab == .mySaves {
                NavigationLink {
                    CreateFromScratchView()
                } label: {
                    Text("Create Custom Workout")
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(.white)
                        .padding(.horizontal, AleoTheme.spacingLG)
                        .padding(.vertical, AleoTheme.spacingMD)
                        .background(AleoTheme.primaryOrange)
                        .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))
                }
                .padding(.top, AleoTheme.spacingLG)
            }

            Spacer()
        }
    }

    @ViewBuilder
    private var searchAndFilters: some View {
        VStack(spacing: AleoTheme.spacingSM) {
            HStack(spacing: AleoTheme.spacingSM) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(AleoTheme.textTertiary)
                TextField("Search workouts", text: $searchText)
                    .foregroundStyle(AleoTheme.textPrimary)
            }
            .padding(AleoTheme.spacingMD)
            .background(AleoTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))

            if selectedTab == .onDemand {
                HStack(spacing: AleoTheme.spacingSM) {
                    Menu {
                        Button("All Splits") { selectedSplitFilter = nil }
                        ForEach([TrainingSplit.abcSplit, .fullBody, .upperLower, .pushPullLegs], id: \.self) { split in
                            Button(split.displayName) { selectedSplitFilter = split }
                        }
                    } label: {
                        filterBadge(title: selectedSplitFilter?.displayName ?? "Split")
                    }

                    Menu {
                        Button("All Goals") { selectedGoalFilter = nil }
                        ForEach(TrainingGoal.allCases, id: \.self) { goal in
                            Button(goal.displayName) { selectedGoalFilter = goal }
                        }
                    } label: {
                        filterBadge(title: selectedGoalFilter?.displayName ?? "Goal")
                    }

                    Menu {
                        ForEach([30, 45, 60, 75, 90, 120], id: \.self) { minutes in
                            Button("Up to \(minutes)m") { maxDurationFilter = minutes }
                        }
                    } label: {
                        filterBadge(title: "<= \(maxDurationFilter)m")
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private func filterBadge(title: String) -> some View {
        HStack(spacing: AleoTheme.spacingXS) {
            Text(title)
                .font(AleoTheme.captionFont)
                .foregroundStyle(AleoTheme.textPrimary)
            Image(systemName: "chevron.down")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(AleoTheme.textTertiary)
        }
        .padding(.horizontal, AleoTheme.spacingSM)
        .padding(.vertical, AleoTheme.spacingXS)
        .background(AleoTheme.surface)
        .clipShape(Capsule())
    }

    private func loadWorkout(_ workout: SavedWorkout, mode: SavedWorkoutLoadMode) {
        showingLoadOptions = false
        if let onLoadWorkout {
            onLoadWorkout(workout, mode)
        }
        dismiss()
    }
}

// MARK: - Supporting Views

struct SavedWorkoutCard: View {
    let workout: SavedWorkout
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            AleoCard {
                VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: AleoTheme.spacingXS) {
                            Text(workout.name)
                                .font(AleoTheme.headlineFont)
                                .foregroundStyle(AleoTheme.textPrimary)

                            HStack(spacing: AleoTheme.spacingSM) {
                                Label("\(workout.exercises.count)", systemImage: "list.bullet")
                                    .font(AleoTheme.captionFont)
                                    .foregroundStyle(AleoTheme.textSecondary)

                                Label("\(workout.estimatedDurationMinutes) min", systemImage: "clock")
                                    .font(AleoTheme.captionFont)
                                    .foregroundStyle(AleoTheme.textSecondary)
                            }
                        }

                        Spacer()

                        // Goal Badge
                        Text(workout.goal.displayName)
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(.white)
                            .padding(.horizontal, AleoTheme.spacingSM)
                            .padding(.vertical, AleoTheme.spacingXS)
                            .background(goalColor(for: workout.goal))
                            .clipShape(Capsule())
                    }

                    // Target Muscles
                    if !workout.targetMuscles.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: AleoTheme.spacingSM) {
                                ForEach(workout.targetMuscles.prefix(5), id: \.self) { muscle in
                                    MuscleChip(name: muscle.displayName, color: AleoTheme.secondaryTeal)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    private func goalColor(for goal: TrainingGoal) -> Color {
        switch goal {
        case .strength: return AleoTheme.destructive
        case .hypertrophy: return AleoTheme.primaryOrange
        case .endurance: return AleoTheme.secondaryTeal
        case .general: return AleoTheme.textSecondary
        }
    }
}

struct LoadWorkoutOptionsSheet: View {
    let workout: SavedWorkout
    let onSelect: (SavedWorkoutLoadMode) -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            AleoTheme.background
                .ignoresSafeArea()

            VStack(spacing: AleoTheme.spacingLG) {
                // Header
                VStack(spacing: AleoTheme.spacingSM) {
                    Text("Load Workout")
                        .font(AleoTheme.titleFont)
                        .foregroundStyle(AleoTheme.textPrimary)

                    Text(workout.name)
                        .font(AleoTheme.bodyFont)
                        .foregroundStyle(AleoTheme.textSecondary)
                }
                .padding(.top, AleoTheme.spacingLG)

                // Load Options
                VStack(spacing: AleoTheme.spacingMD) {
                    LoadOptionCard(
                        title: "Load Exact",
                        subtitle: "Keep all exercises, sets, reps, and weights exactly as saved",
                        icon: "doc.on.doc"
                    ) {
                        onSelect(.exact)
                        dismiss()
                    }

                    LoadOptionCard(
                        title: "Regenerate Sets & Reps",
                        subtitle: "Keep exercises but recalculate programming based on current plan",
                        icon: "arrow.triangle.2.circlepath"
                    ) {
                        onSelect(.regenerateSetsReps)
                        dismiss()
                    }

                    LoadOptionCard(
                        title: "Regenerate Weight Only",
                        subtitle: "Keep structure but update weights based on recent progress",
                        icon: "scalemass"
                    ) {
                        onSelect(.regenerateWeightOnly)
                        dismiss()
                    }
                }

                Spacer()

                Button {
                    dismiss()
                } label: {
                    Text("Cancel")
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(AleoTheme.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, AleoTheme.spacingMD)
                        .background(AleoTheme.surfaceElevated)
                        .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))
                }
            }
            .padding(AleoTheme.spacingLG)
        }
    }
}

struct LoadOptionCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            AleoCard {
                HStack(spacing: AleoTheme.spacingMD) {
                    Image(systemName: icon)
                        .foregroundStyle(AleoTheme.primaryOrange)
                        .font(.system(size: 24))
                        .frame(width: 32)

                    VStack(alignment: .leading, spacing: AleoTheme.spacingXS) {
                        Text(title)
                            .font(AleoTheme.headlineFont)
                            .foregroundStyle(AleoTheme.textPrimary)

                        Text(subtitle)
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textSecondary)
                            .multilineTextAlignment(.leading)
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .foregroundStyle(AleoTheme.textTertiary)
                        .font(.system(size: 14))
                }
            }
        }
    }
}
