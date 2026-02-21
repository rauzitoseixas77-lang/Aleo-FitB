import SwiftUI

struct RecoveryView: View {
    @Environment(AppContainer.self) private var container
    @State private var viewModel: RecoveryViewModel
    @State private var selectedState: RecoveryState?
    @State private var adjustmentValue: Double = 0

    init(viewModel: RecoveryViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        ScrollView {
            VStack(spacing: AleoTheme.spacingLG) {
                // Stats header
                statsHeader

                // Muscle groups visualization
                muscleGroupsList

                Spacer()
            }
            .padding(AleoTheme.spacingMD)
        }
        .background(AleoTheme.background)
        .onAppear {
            viewModel.load()
        }
        .sheet(item: $selectedState) { state in
            adjustmentSheet(for: state)
        }
    }

    private var statsHeader: some View {
        HStack(spacing: AleoTheme.spacingXL) {
            StatBadge(
                label: "DAYS SINCE LAST WORKOUT",
                value: "\(viewModel.daysSinceLastWorkout)"
            )

            StatBadge(
                label: "FRESH MUSCLE GROUPS",
                value: "\(viewModel.freshMuscleGroupCount)"
            )
        }
        .frame(maxWidth: .infinity)
        .padding(AleoTheme.spacingMD)
    }

    private var muscleGroupsList: some View {
        VStack(spacing: AleoTheme.spacingLG) {
            // Push muscles
            muscleGroupSection(category: .push, title: "Push Muscles")

            // Pull muscles
            muscleGroupSection(category: .pull, title: "Pull Muscles")

            // Leg muscles
            muscleGroupSection(category: .legs, title: "Leg Muscles")
        }
    }

    private func muscleGroupSection(category: MuscleCategory, title: String) -> some View {
        let states = viewModel.recoveryStates(for: category)

        return Group {
            if !states.isEmpty {
                AleoCard {
                    VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
                        Text(title)
                            .font(AleoTheme.headlineFont)
                            .foregroundStyle(AleoTheme.textPrimary)

                        VStack(spacing: AleoTheme.spacingSM) {
                            ForEach(states, id: \.muscleGroup) { state in
                                if let muscle = state.muscleGroupEnum {
                                    MuscleRecoveryBar(
                                        muscleName: muscle.displayName,
                                        freshness: viewModel.freshness(for: state),
                                        color: viewModel.freshnessColor(for: state)
                                    ) {
                                        selectedState = state
                                        adjustmentValue = state.manualAdjustment
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    private func adjustmentSheet(for state: RecoveryState) -> some View {
        NavigationStack {
            VStack(spacing: AleoTheme.spacingXL) {
                if let muscle = state.muscleGroupEnum {
                    // Current freshness display
                    VStack(spacing: AleoTheme.spacingSM) {
                        Text(muscle.displayName)
                            .font(AleoTheme.titleFont)
                            .foregroundStyle(AleoTheme.textPrimary)

                        Text("Current Freshness")
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textTertiary)
                            .textCase(.uppercase)

                        Text("\(Int(viewModel.freshness(for: state)))%")
                            .font(AleoTheme.statFont)
                            .foregroundStyle(viewModel.freshnessColor(for: state))
                    }

                    // Manual adjustment slider
                    VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
                        Text("Manual Adjustment: \(Int(adjustmentValue)) points")
                            .font(AleoTheme.subheadlineFont)
                            .foregroundStyle(AleoTheme.textPrimary)

                        Slider(value: $adjustmentValue, in: -50...50, step: 5)
                            .tint(AleoTheme.primaryOrange)

                        HStack {
                            Text("-50")
                                .font(AleoTheme.captionFont)
                                .foregroundStyle(AleoTheme.textTertiary)
                            Spacer()
                            Text("0")
                                .font(AleoTheme.captionFont)
                                .foregroundStyle(AleoTheme.textTertiary)
                            Spacer()
                            Text("+50")
                                .font(AleoTheme.captionFont)
                                .foregroundStyle(AleoTheme.textTertiary)
                        }
                    }
                    .padding(.horizontal, AleoTheme.spacingMD)

                    // Info text
                    Text("Adjust this value if you feel more or less recovered than calculated.")
                        .font(AleoTheme.bodyFont)
                        .foregroundStyle(AleoTheme.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, AleoTheme.spacingMD)

                    Spacer()

                    // Save button
                    AleoButton("Save Adjustment") {
                        viewModel.updateManualAdjustment(for: state, adjustment: adjustmentValue)
                        selectedState = nil
                    }
                    .padding(.horizontal, AleoTheme.spacingMD)
                }
            }
            .padding(.top, AleoTheme.spacingXL)
            .background(AleoTheme.background)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        selectedState = nil
                    }
                    .foregroundStyle(AleoTheme.textSecondary)
                }
            }
        }
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
}
