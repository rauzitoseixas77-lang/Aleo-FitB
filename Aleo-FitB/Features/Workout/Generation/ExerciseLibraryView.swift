import SwiftUI
import SwiftData

struct ExerciseLibraryView: View {
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Exercise.name) private var exercises: [Exercise]

    let onAddExercise: (Exercise) -> Void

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
        ZStack {
            AleoTheme.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                filtersSection

                if filteredExercises.isEmpty {
                    ContentUnavailableView("No Exercises", systemImage: "dumbbell", description: Text("Adjust filters to find more exercises."))
                        .foregroundStyle(AleoTheme.textSecondary)
                } else {
                    List {
                        ForEach(filteredExercises) { exercise in
                            Button {
                                onAddExercise(exercise)
                            } label: {
                                ExerciseLibraryRow(exercise: exercise)
                                    .listRowBackground(AleoTheme.surface)
                            }
                            .listRowInsets(EdgeInsets(top: 8, leading: 12, bottom: 8, trailing: 12))
                            .listRowSeparator(.hidden)
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .background(AleoTheme.background)
                }
            }
        }
        .navigationTitle("Exercise Library")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Close") {
                    dismiss()
                }
                .foregroundStyle(AleoTheme.textSecondary)
            }
        }
    }

    private var filtersSection: some View {
        VStack(spacing: AleoTheme.spacingSM) {
            HStack(spacing: AleoTheme.spacingSM) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(AleoTheme.textTertiary)
                TextField("Search exercises", text: $searchText)
                    .foregroundStyle(AleoTheme.textPrimary)
            }
            .padding(AleoTheme.spacingMD)
            .background(AleoTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))

            HStack(spacing: AleoTheme.spacingSM) {
                Menu {
                    Button("All Muscles") { selectedMuscle = nil }
                    ForEach(MuscleGroup.allCases) { muscle in
                        Button(muscle.displayName) { selectedMuscle = muscle }
                    }
                } label: {
                    filterChip(title: selectedMuscle?.displayName ?? "Muscle")
                }

                Menu {
                    Button("All Equipment") { selectedEquipment = nil }
                    ForEach(ExerciseEquipment.allCases) { equipment in
                        Button(equipment.displayName) { selectedEquipment = equipment }
                    }
                } label: {
                    filterChip(title: selectedEquipment?.displayName ?? "Equipment")
                }

                Spacer()
            }
        }
        .padding(AleoTheme.spacingLG)
    }

    private func filterChip(title: String) -> some View {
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
}

private struct ExerciseLibraryRow: View {
    let exercise: Exercise

    var body: some View {
        AleoCard {
            HStack(alignment: .top, spacing: AleoTheme.spacingSM) {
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

                Image(systemName: "plus.circle.fill")
                    .font(.title3)
                    .foregroundStyle(AleoTheme.primaryOrange)
            }
        }
    }
}
