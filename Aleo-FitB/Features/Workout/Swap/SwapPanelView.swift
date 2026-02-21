import SwiftUI

struct SwapPanelView: View {
    @Environment(\.dismiss) private var dismiss
    let viewModel: WorkoutHomeViewModel

    @State private var selectedDuration: Double = 60

    var body: some View {
        NavigationStack {
            ZStack {
                AleoTheme.background
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: AleoTheme.spacingLG) {
                        // Duration Override
                        durationSection

                        Divider()
                            .background(AleoTheme.surfaceElevated)

                        // Swap Options
                        swapOptionsSection

                        Divider()
                            .background(AleoTheme.surfaceElevated)

                        // Browse Options
                        browseOptionsSection
                    }
                    .padding(AleoTheme.spacingLG)
                }
            }
            .navigationTitle("Swap Workout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundStyle(AleoTheme.textSecondary)
                }
            }
        }
    }

    // MARK: - Duration Section

    private var durationSection: some View {
        VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
            Text("Workout Duration")
                .font(AleoTheme.headlineFont)
                .foregroundStyle(AleoTheme.textPrimary)

            VStack(spacing: AleoTheme.spacingSM) {
                HStack {
                    Text("\(Int(selectedDuration)) minutes")
                        .font(AleoTheme.statFont.weight(.semibold))
                        .foregroundStyle(AleoTheme.primaryOrange)

                    Spacer()
                }

                Slider(value: $selectedDuration, in: 15...90, step: 5)
                    .tint(AleoTheme.primaryOrange)

                HStack {
                    Text("15 min")
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textTertiary)
                    Spacer()
                    Text("90 min")
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textTertiary)
                }
            }

            Button {
                dismiss()
            } label: {
                Text("Apply Duration")
                    .font(AleoTheme.headlineFont)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AleoTheme.spacingSM)
                    .background(AleoTheme.primaryOrange)
                    .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))
            }
        }
    }

    // MARK: - Swap Options

    private var swapOptionsSection: some View {
        VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
            Text("Swap Focus")
                .font(AleoTheme.headlineFont)
                .foregroundStyle(AleoTheme.textPrimary)

            swapOptionButton(
                title: "Swap Muscle Focus",
                subtitle: "Change target muscle groups",
                icon: "figure.strengthtraining.traditional",
                action: {
                    // Future: Show muscle selector
                    Task {
                        await viewModel.cycleToNextWorkout()
                        dismiss()
                    }
                }
            )

            swapOptionButton(
                title: "Randomize Exercises",
                subtitle: "Keep same muscles, different exercises",
                icon: "shuffle",
                action: {
                    Task {
                        await viewModel.cycleToNextWorkout()
                        dismiss()
                    }
                }
            )
        }
    }

    // MARK: - Browse Options

    private var browseOptionsSection: some View {
        VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
            Text("Browse Workouts")
                .font(AleoTheme.headlineFont)
                .foregroundStyle(AleoTheme.textPrimary)

            swapOptionButton(
                title: "Pick from Saved",
                subtitle: "Choose a previously saved workout",
                icon: "bookmark.fill",
                action: {
                    // Future: Navigate to saved workouts
                    dismiss()
                }
            )

            swapOptionButton(
                title: "Create from Scratch",
                subtitle: "Build your own custom workout",
                icon: "plus.square.fill",
                action: {
                    // Future: Navigate to workout builder
                    dismiss()
                }
            )

            swapOptionButton(
                title: "On-Demand Library",
                subtitle: "Browse pre-built workout templates",
                icon: "books.vertical.fill",
                action: {
                    // Future: Navigate to template library
                    dismiss()
                }
            )
        }
    }

    // MARK: - Option Button

    private func swapOptionButton(
        title: String,
        subtitle: String,
        icon: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: AleoTheme.spacingMD) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(AleoTheme.primaryOrange)
                    .frame(width: 44, height: 44)
                    .background(AleoTheme.surfaceElevated)
                    .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusSM))

                VStack(alignment: .leading, spacing: AleoTheme.spacingXS) {
                    Text(title)
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(AleoTheme.textPrimary)

                    Text(subtitle)
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textSecondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(AleoTheme.textTertiary)
            }
            .padding(AleoTheme.spacingMD)
            .background(AleoTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))
        }
    }
}
