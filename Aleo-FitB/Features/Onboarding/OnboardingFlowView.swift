import SwiftUI
import SwiftData

struct OnboardingFlowView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(AppContainer.self) private var container

    @State private var currentStep: Int = 0
    @State private var selectedGoal: TrainingGoal = .hypertrophy
    @State private var selectedSplit: TrainingSplit = .abcSplit
    @State private var workoutsPerWeek: Int = 4
    @State private var selectedDays: Set<Int> = []
    @State private var defaultDuration: Double = 60
    @State private var selectedEquipment: Set<ExerciseEquipment> = []

    let onComplete: () -> Void

    private let totalSteps = 7

    var body: some View {
        ZStack {
            AleoTheme.background
                .ignoresSafeArea()

            VStack(spacing: AleoTheme.spacingLG) {
                progressIndicator

                TabView(selection: $currentStep) {
                    welcomeStep.tag(0)
                    goalStep.tag(1)
                    programStep.tag(2)
                    scheduleStep.tag(3)
                    durationStep.tag(4)
                    equipmentStep.tag(5)
                    readyStep.tag(6)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                navigationButtons
            }
            .padding(.vertical, AleoTheme.spacingLG)
        }
    }

    // MARK: - Progress Indicator

    private var progressIndicator: some View {
        HStack(spacing: AleoTheme.spacingSM) {
            ForEach(0..<totalSteps, id: \.self) { step in
                Circle()
                    .fill(step == currentStep ? AleoTheme.primaryOrange : AleoTheme.surfaceElevated)
                    .frame(width: 8, height: 8)
            }
        }
        .padding(.top, AleoTheme.spacingLG)
    }

    // MARK: - Steps

    private var welcomeStep: some View {
        OnboardingStepView(
            title: "Aleo",
            subtitle: "Your Health Coach"
        ) {
            VStack(spacing: AleoTheme.spacingXL) {
                Image(systemName: "hammer.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(AleoTheme.primaryOrange)
                    .padding(.vertical, AleoTheme.spacingXL)

                Text("Intelligent workout programming that adapts to your recovery, equipment, and goals.")
                    .font(AleoTheme.bodyFont)
                    .foregroundStyle(AleoTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, AleoTheme.spacingLG)
            }
        }
    }

    private var goalStep: some View {
        OnboardingStepView(
            title: "What's your training goal?",
            subtitle: "We'll optimize your program accordingly"
        ) {
            VStack(spacing: AleoTheme.spacingMD) {
                ForEach(TrainingGoal.allCases) { goal in
                    SelectionCard(
                        title: goal.displayName,
                        subtitle: goalSubtitle(for: goal),
                        isSelected: selectedGoal == goal
                    ) {
                        selectedGoal = goal
                    }
                }
            }
        }
    }

    private var programStep: some View {
        OnboardingStepView(
            title: "Choose your program",
            subtitle: "Select how you'd like to structure your workouts"
        ) {
            VStack(spacing: AleoTheme.spacingMD) {
                ForEach(TrainingSplit.allCases.filter { $0 != .custom }) { split in
                    SelectionCard(
                        title: split.displayName,
                        subtitle: split.subtitle,
                        isSelected: selectedSplit == split
                    ) {
                        selectedSplit = split
                    }
                }
            }
        }
    }

    private var scheduleStep: some View {
        OnboardingStepView(
            title: "How many days per week?",
            subtitle: "Choose your training frequency"
        ) {
            VStack(spacing: AleoTheme.spacingXL) {
                Stepper(value: $workoutsPerWeek, in: 1...7) {
                    HStack {
                        Text("Workouts per week")
                            .font(AleoTheme.headlineFont)
                            .foregroundStyle(AleoTheme.textPrimary)
                        Spacer()
                        Text("\(workoutsPerWeek)")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundStyle(AleoTheme.primaryOrange)
                    }
                }
                .padding(AleoTheme.spacingMD)
                .background(AleoTheme.surface)
                .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))

                VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
                    Text("Preferred Days (Optional)")
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(AleoTheme.textPrimary)

                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: AleoTheme.spacingSM) {
                        ForEach(1...7, id: \.self) { day in
                            DayButton(day: day, isSelected: selectedDays.contains(day)) {
                                if selectedDays.contains(day) {
                                    selectedDays.remove(day)
                                } else {
                                    selectedDays.insert(day)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    private var durationStep: some View {
        OnboardingStepView(
            title: "Default workout duration",
            subtitle: "How long do your typical workouts last?"
        ) {
            VStack(spacing: AleoTheme.spacingLG) {
                Text("\(Int(defaultDuration)) minutes")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundStyle(AleoTheme.primaryOrange)

                Slider(value: $defaultDuration, in: 15...90, step: 5)
                    .tint(AleoTheme.primaryOrange)
                    .padding(.horizontal, AleoTheme.spacingMD)

                HStack {
                    Text("15 min")
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textTertiary)
                    Spacer()
                    Text("90 min")
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textTertiary)
                }
                .padding(.horizontal, AleoTheme.spacingMD)
            }
        }
    }

    private var equipmentStep: some View {
        OnboardingStepView(
            title: "What equipment do you have?",
            subtitle: "Select all that apply"
        ) {
            ScrollView {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: AleoTheme.spacingMD) {
                    ForEach(ExerciseEquipment.allCases) { equipment in
                        EquipmentCard(
                            equipment: equipment,
                            isSelected: selectedEquipment.contains(equipment)
                        ) {
                            if selectedEquipment.contains(equipment) {
                                selectedEquipment.remove(equipment)
                            } else {
                                selectedEquipment.insert(equipment)
                            }
                        }
                    }
                }
            }
        }
    }

    private var readyStep: some View {
        OnboardingStepView(
            title: "You're all set!",
            subtitle: "Here's your training plan summary"
        ) {
            VStack(spacing: AleoTheme.spacingLG) {
                AleoCard {
                    VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
                        SummaryRow(label: "Goal", value: selectedGoal.displayName)
                        SummaryRow(label: "Program", value: selectedSplit.displayName)
                        SummaryRow(label: "Frequency", value: "\(workoutsPerWeek)x per week")
                        SummaryRow(label: "Duration", value: "\(Int(defaultDuration)) min")
                        SummaryRow(label: "Equipment", value: "\(selectedEquipment.count) types")
                        SummaryRow(label: "Experience", value: "Set later in My Plan")
                    }
                }

                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(AleoTheme.success)
            }
        }
    }

    // MARK: - Navigation Buttons

    private var navigationButtons: some View {
        HStack(spacing: AleoTheme.spacingMD) {
            if currentStep > 0 {
                Button {
                    withAnimation {
                        currentStep -= 1
                    }
                } label: {
                    Text("Back")
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(AleoTheme.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, AleoTheme.spacingMD)
                        .background(AleoTheme.surfaceElevated)
                        .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))
                }
            }

            Button {
                if currentStep < totalSteps - 1 {
                    withAnimation {
                        currentStep += 1
                    }
                } else {
                    completeOnboarding()
                }
            } label: {
                Text(currentStep == totalSteps - 1 ? "Start Training" : (currentStep == 0 ? "Get Started" : "Next"))
                    .font(AleoTheme.headlineFont)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AleoTheme.spacingMD)
                    .background(AleoTheme.primaryOrange)
                    .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))
            }
        }
        .padding(.horizontal, AleoTheme.spacingLG)
    }

    // MARK: - Helpers

    private func goalSubtitle(for goal: TrainingGoal) -> String {
        switch goal {
        case .strength: return "Build maximum power"
        case .hypertrophy: return "Maximize muscle growth"
        case .endurance: return "Improve stamina"
        case .general: return "Overall fitness"
        }
    }

    private func completeOnboarding() {
        // Create TrainingPlan
        let plan = TrainingPlan(
            goal: selectedGoal,
            split: selectedSplit,
            experienceLevel: .intermediate,
            defaultDurationMinutes: Int(defaultDuration),
            workoutsPerWeek: workoutsPerWeek,
            preferredDays: Array(selectedDays).sorted()
        )
        modelContext.insert(plan)

        // Create EquipmentProfile
        let equipment = EquipmentProfile(
            availableEquipment: Array(selectedEquipment)
        )
        modelContext.insert(equipment)

        // Create or update UserPreferences
        let preferences = UserPreferences(id: "default")
        preferences.hasCompletedOnboarding = true
        preferences.weeklyWorkoutGoal = workoutsPerWeek
        modelContext.insert(preferences)

        // Save context
        modelContext.saveQuietly()

        onComplete()
    }
}

// MARK: - Supporting Views

struct SelectionCard: View {
    let title: String
    let subtitle: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: AleoTheme.spacingXS) {
                    Text(title)
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(AleoTheme.textPrimary)
                    Text(subtitle)
                        .font(AleoTheme.subheadlineFont)
                        .foregroundStyle(AleoTheme.textSecondary)
                }
                Spacer()
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? AleoTheme.primaryOrange : AleoTheme.textTertiary)
                    .font(.system(size: 24))
            }
            .padding(AleoTheme.spacingMD)
            .background(isSelected ? AleoTheme.surfaceElevated : AleoTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))
            .overlay(
                RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD)
                    .stroke(isSelected ? AleoTheme.primaryOrange : Color.clear, lineWidth: 2)
            )
        }
    }
}

struct DayButton: View {
    let day: Int
    let isSelected: Bool
    let action: () -> Void

    private var dayName: String {
        ["S", "M", "T", "W", "T", "F", "S"][day - 1]
    }

    var body: some View {
        Button(action: action) {
            Text(dayName)
                .font(AleoTheme.headlineFont)
                .foregroundStyle(isSelected ? .white : AleoTheme.textSecondary)
                .frame(width: 44, height: 44)
                .background(isSelected ? AleoTheme.primaryOrange : AleoTheme.surfaceElevated)
                .clipShape(Circle())
        }
    }
}

struct EquipmentCard: View {
    let equipment: ExerciseEquipment
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: AleoTheme.spacingSM) {
                Image(systemName: iconName(for: equipment))
                    .font(.system(size: 32))
                    .foregroundStyle(isSelected ? AleoTheme.primaryOrange : AleoTheme.textSecondary)

                Text(equipment.displayName)
                    .font(AleoTheme.captionFont)
                    .foregroundStyle(AleoTheme.textPrimary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity)
            .padding(AleoTheme.spacingMD)
            .background(isSelected ? AleoTheme.surfaceElevated : AleoTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))
            .overlay(
                RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD)
                    .stroke(isSelected ? AleoTheme.primaryOrange : Color.clear, lineWidth: 2)
            )
        }
    }

    private func iconName(for equipment: ExerciseEquipment) -> String {
        switch equipment {
        case .barbell: return "line.3.horizontal"
        case .dumbbell: return "scalemass.fill"
        case .cable: return "line.diagonal"
        case .machine: return "gearshape.fill"
        case .bodyweight: return "figure.stand"
        case .kettlebell: return "figure.cooldown"
        case .resistanceBand: return "link"
        case .smithMachine: return "square.stack.3d.up.fill"
        case .trapBar: return "hexagon"
        case .ezBar: return "waveform.path"
        }
    }
}

struct SummaryRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(AleoTheme.bodyFont)
                .foregroundStyle(AleoTheme.textSecondary)
            Spacer()
            Text(value)
                .font(AleoTheme.headlineFont)
                .foregroundStyle(AleoTheme.textPrimary)
        }
    }
}
