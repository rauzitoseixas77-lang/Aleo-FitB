import SwiftUI
import SwiftData

struct PlanSettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(AppContainer.self) private var container

    @Query private var plans: [TrainingPlan]
    @Query private var exercises: [Exercise]

    private var plan: TrainingPlan? { plans.first }

    @State private var selectedSplit: TrainingSplit = .abcSplit
    @State private var workoutsPerWeek: Int = 4
    @State private var defaultDuration: Double = 60
    @State private var selectedGoal: TrainingGoal = .hypertrophy
    @State private var experienceLevel: ExperienceLevel = .intermediate
    @State private var variability: Variability = .balanced
    @State private var enableCircuits: Bool = false
    @State private var enableSupersets: Bool = false
    @State private var enableTimedIntervals: Bool = false
    @State private var includeWarmup: Bool = true
    @State private var includeCooldown: Bool = true
    @State private var includeCardio: Bool = false
    @State private var isPregnancyMode: Bool = false
    @State private var showingExercisePreferences: Bool = false

    var body: some View {
        ZStack {
            AleoTheme.background
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: AleoTheme.spacingLG) {
                    // Program Structure
                    SettingsSection(title: "Program Structure") {
                        AleoCard {
                            VStack(spacing: AleoTheme.spacingMD) {
                                HStack {
                                    Text("Training Split")
                                        .font(AleoTheme.bodyFont)
                                        .foregroundStyle(AleoTheme.textPrimary)
                                    Spacer()
                                    Picker("", selection: $selectedSplit) {
                                        ForEach(TrainingSplit.allCases.filter { $0 != .custom }) { split in
                                            Text(split.displayName).tag(split)
                                        }
                                    }
                                    .tint(AleoTheme.primaryOrange)
                                }

                                Text(selectedSplit.subtitle)
                                    .font(AleoTheme.captionFont)
                                    .foregroundStyle(AleoTheme.textTertiary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                        .onChange(of: selectedSplit) { _, newValue in
                            plan?.split = newValue
                            plan?.updatedAt = Date()
                            modelContext.saveQuietly()
                        }

                        AleoCard {
                            Stepper(value: $workoutsPerWeek, in: 1...7) {
                                HStack {
                                    Text("Workouts per Week")
                                        .font(AleoTheme.bodyFont)
                                        .foregroundStyle(AleoTheme.textPrimary)
                                    Spacer()
                                    Text("\(workoutsPerWeek)")
                                        .font(AleoTheme.headlineFont)
                                        .foregroundStyle(AleoTheme.primaryOrange)
                                }
                            }
                        }
                        .onChange(of: workoutsPerWeek) { _, newValue in
                            plan?.workoutsPerWeek = newValue
                            plan?.updatedAt = Date()
                            modelContext.saveQuietly()
                        }

                        AleoCard {
                            VStack(spacing: AleoTheme.spacingMD) {
                                HStack {
                                    Text("Default Duration")
                                        .font(AleoTheme.bodyFont)
                                        .foregroundStyle(AleoTheme.textPrimary)
                                    Spacer()
                                    Text("\(Int(defaultDuration)) min")
                                        .font(AleoTheme.headlineFont)
                                        .foregroundStyle(AleoTheme.primaryOrange)
                                }

                                Slider(value: $defaultDuration, in: 15...90, step: 5)
                                    .tint(AleoTheme.primaryOrange)
                            }
                        }
                        .onChange(of: defaultDuration) { _, newValue in
                            plan?.defaultDurationMinutes = Int(newValue)
                            plan?.updatedAt = Date()
                            modelContext.saveQuietly()
                        }
                    }

                    // Goals & Experience
                    SettingsSection(title: "Goals & Experience") {
                        AleoCard {
                            VStack(spacing: AleoTheme.spacingMD) {
                                HStack {
                                    Text("Training Goal")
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
                        .onChange(of: selectedGoal) { _, newValue in
                            plan?.goal = newValue
                            plan?.updatedAt = Date()
                            modelContext.saveQuietly()
                        }

                        AleoCard {
                            VStack(spacing: AleoTheme.spacingMD) {
                                HStack {
                                    Text("Experience Level")
                                        .font(AleoTheme.bodyFont)
                                        .foregroundStyle(AleoTheme.textPrimary)
                                    Spacer()
                                }

                                Picker("", selection: $experienceLevel) {
                                    ForEach(ExperienceLevel.allCases) { level in
                                        Text(level.displayName).tag(level)
                                    }
                                }
                                .pickerStyle(.segmented)
                            }
                        }
                        .onChange(of: experienceLevel) { _, newValue in
                            plan?.experienceLevel = newValue
                            plan?.updatedAt = Date()
                            modelContext.saveQuietly()
                        }

                        AleoCard {
                            VStack(spacing: AleoTheme.spacingMD) {
                                HStack {
                                    Text("Variability")
                                        .font(AleoTheme.bodyFont)
                                        .foregroundStyle(AleoTheme.textPrimary)
                                    Spacer()
                                }

                                Picker("", selection: $variability) {
                                    ForEach(Variability.allCases, id: \.self) { v in
                                        Text(v.rawValue.capitalized).tag(v)
                                    }
                                }
                                .pickerStyle(.segmented)

                                Text("Consistent = same exercises each week. Variable = frequently rotate exercises.")
                                    .font(AleoTheme.captionFont)
                                    .foregroundStyle(AleoTheme.textTertiary)
                            }
                        }
                        .onChange(of: variability) { _, newValue in
                            plan?.variability = newValue
                            plan?.updatedAt = Date()
                            modelContext.saveQuietly()
                        }
                    }

                    // Advanced Features
                    SettingsSection(title: "Advanced Features") {
                        ToggleRow(
                            title: "Enable Circuits",
                            subtitle: "Multiple exercises back-to-back",
                            isOn: $enableCircuits
                        )
                        .onChange(of: enableCircuits) { _, newValue in
                            plan?.enableCircuits = newValue
                            plan?.updatedAt = Date()
                            modelContext.saveQuietly()
                        }

                        ToggleRow(
                            title: "Enable Supersets",
                            subtitle: "Pair opposing muscle groups",
                            isOn: $enableSupersets
                        )
                        .onChange(of: enableSupersets) { _, newValue in
                            plan?.enableSupersets = newValue
                            plan?.updatedAt = Date()
                            modelContext.saveQuietly()
                        }

                        ToggleRow(
                            title: "Enable Timed Intervals",
                            subtitle: "Work for time instead of reps",
                            isOn: $enableTimedIntervals
                        )
                        .onChange(of: enableTimedIntervals) { _, newValue in
                            plan?.enableTimedIntervals = newValue
                            plan?.updatedAt = Date()
                            modelContext.saveQuietly()
                        }
                    }

                    // Workout Components
                    SettingsSection(title: "Workout Components") {
                        ToggleRow(
                            title: "Include Warmup",
                            subtitle: "Dynamic stretching and mobility",
                            isOn: $includeWarmup
                        )
                        .onChange(of: includeWarmup) { _, newValue in
                            plan?.includeWarmup = newValue
                            plan?.updatedAt = Date()
                            modelContext.saveQuietly()
                        }

                        ToggleRow(
                            title: "Include Cooldown",
                            subtitle: "Static stretching and recovery",
                            isOn: $includeCooldown
                        )
                        .onChange(of: includeCooldown) { _, newValue in
                            plan?.includeCooldown = newValue
                            plan?.updatedAt = Date()
                            modelContext.saveQuietly()
                        }

                        ToggleRow(
                            title: "Include Cardio",
                            subtitle: "Add cardio finishers to workouts",
                            isOn: $includeCardio
                        )
                        .onChange(of: includeCardio) { _, newValue in
                            plan?.includeCardio = newValue
                            plan?.updatedAt = Date()
                            modelContext.saveQuietly()
                        }
                    }

                    // Special Modes
                    SettingsSection(title: "Special Modes") {
                        AleoCard {
                            VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
                                Toggle(isOn: $isPregnancyMode) {
                                    VStack(alignment: .leading, spacing: AleoTheme.spacingXS) {
                                        Text("Pregnancy Mode")
                                            .font(AleoTheme.headlineFont)
                                            .foregroundStyle(AleoTheme.textPrimary)
                                        Text("Modifies exercise selection and intensity for prenatal safety")
                                            .font(AleoTheme.captionFont)
                                            .foregroundStyle(AleoTheme.textSecondary)
                                    }
                                }
                                .tint(AleoTheme.primaryOrange)

                                if isPregnancyMode {
                                    Text("Excludes: prone exercises, supine work after 1st trimester, heavy core compression, ballistic movements.")
                                        .font(AleoTheme.captionFont)
                                        .foregroundStyle(AleoTheme.textTertiary)
                                        .padding(.top, AleoTheme.spacingXS)
                                }
                            }
                        }
                        .onChange(of: isPregnancyMode) { _, newValue in
                            plan?.isPregnancyMode = newValue
                            plan?.updatedAt = Date()
                            modelContext.saveQuietly()
                        }
                    }

                    // Exercise Preferences
                    SettingsSection(title: "Exercise Preferences") {
                        NavigationLink {
                            ExercisePreferencesView()
                        } label: {
                            AleoCard {
                                HStack {
                                    Image(systemName: "list.bullet.clipboard")
                                        .foregroundStyle(AleoTheme.primaryOrange)
                                        .font(.system(size: 20))

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Manage Exercise Preferences")
                                            .font(AleoTheme.headlineFont)
                                            .foregroundStyle(AleoTheme.textPrimary)
                                        Text("Recommend more, less, or exclude exercises")
                                            .font(AleoTheme.captionFont)
                                            .foregroundStyle(AleoTheme.textSecondary)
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
                .padding(.horizontal, AleoTheme.spacingLG)
                .padding(.vertical, AleoTheme.spacingLG)
            }
        }
        .navigationTitle("My Plan")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            loadPlanSettings()
        }
    }

    private func loadPlanSettings() {
        guard let plan = plan else { return }
        selectedSplit = plan.split
        workoutsPerWeek = plan.workoutsPerWeek
        defaultDuration = Double(plan.defaultDurationMinutes)
        selectedGoal = plan.goal
        experienceLevel = plan.experienceLevel
        variability = plan.variability
        enableCircuits = plan.enableCircuits
        enableSupersets = plan.enableSupersets
        enableTimedIntervals = plan.enableTimedIntervals
        includeWarmup = plan.includeWarmup
        includeCooldown = plan.includeCooldown
        includeCardio = plan.includeCardio
        isPregnancyMode = plan.isPregnancyMode
    }
}

// MARK: - Supporting Views

struct ToggleRow: View {
    let title: String
    let subtitle: String
    @Binding var isOn: Bool

    var body: some View {
        AleoCard {
            Toggle(isOn: $isOn) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(AleoTheme.textPrimary)
                    Text(subtitle)
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textSecondary)
                }
            }
            .tint(AleoTheme.primaryOrange)
        }
    }
}

// MARK: - Exercise Preferences View

struct ExercisePreferencesView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var preferences: [UserPreferences]
    @Query private var exercises: [Exercise]

    private var userPrefs: UserPreferences? { preferences.first }

    @State private var recommendMore: Set<String> = []
    @State private var recommendLess: Set<String> = []
    @State private var excluded: Set<String> = []
    @State private var searchText: String = ""
    @State private var selectedTab: PreferenceTab = .recommendMore

    enum PreferenceTab: String, CaseIterable {
        case recommendMore = "Recommend More"
        case recommendLess = "Recommend Less"
        case exclude = "Exclude"
    }

    var filteredExercises: [Exercise] {
        exercises.filter { exercise in
            searchText.isEmpty || exercise.name.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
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

                // Tab Picker
                Picker("Preference", selection: $selectedTab) {
                    ForEach(PreferenceTab.allCases, id: \.self) { tab in
                        Text(tab.rawValue).tag(tab)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, AleoTheme.spacingLG)

                // Exercise List
                ScrollView {
                    LazyVStack(spacing: AleoTheme.spacingSM) {
                        ForEach(filteredExercises) { exercise in
                            ExercisePreferenceRow(
                                exercise: exercise,
                                isSelected: isSelected(exercise.id),
                                onToggle: { togglePreference(exercise.id) }
                            )
                        }
                    }
                    .padding(AleoTheme.spacingLG)
                }
            }
        }
        .navigationTitle("Exercise Preferences")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            loadPreferences()
        }
    }

    private func loadPreferences() {
        guard let prefs = userPrefs else { return }
        recommendMore = Set(prefs.recommendMoreExerciseIds)
        recommendLess = Set(prefs.recommendLessExerciseIds)
        excluded = Set(prefs.excludedExerciseIds)
    }

    private func isSelected(_ id: String) -> Bool {
        switch selectedTab {
        case .recommendMore: return recommendMore.contains(id)
        case .recommendLess: return recommendLess.contains(id)
        case .exclude: return excluded.contains(id)
        }
    }

    private func togglePreference(_ id: String) {
        // Remove from other lists first
        recommendMore.remove(id)
        recommendLess.remove(id)
        excluded.remove(id)

        // Add to current list if not already there
        switch selectedTab {
        case .recommendMore:
            recommendMore.insert(id)
        case .recommendLess:
            recommendLess.insert(id)
        case .exclude:
            excluded.insert(id)
        }

        // Save to preferences
        guard let prefs = userPrefs else { return }
        prefs.recommendMoreExerciseIds = Array(recommendMore)
        prefs.recommendLessExerciseIds = Array(recommendLess)
        prefs.excludedExerciseIds = Array(excluded)
        modelContext.saveQuietly()
    }
}

struct ExercisePreferenceRow: View {
    let exercise: Exercise
    let isSelected: Bool
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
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

                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(isSelected ? AleoTheme.primaryOrange : AleoTheme.textTertiary)
                        .font(.system(size: 24))
                }
            }
        }
    }
}
