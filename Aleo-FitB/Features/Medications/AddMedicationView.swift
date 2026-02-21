import SwiftUI
import SwiftData

struct AddMedicationView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(AppContainer.self) private var container

    @State private var name = ""
    @State private var dosage = ""
    @State private var instructions = ""
    @State private var frequency: MedicationFrequency = .daily
    @State private var scheduledTime = Date()
    @State private var errorMessage: String?

    var body: some View {
        ZStack {
            AleoTheme.background
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: AleoTheme.spacingLG) {
                    // Medication Name
                    AleoCard {
                        VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
                            Text("Medication Name")
                                .font(AleoTheme.headlineFont)
                                .foregroundStyle(AleoTheme.textPrimary)

                            TextField("e.g., Metformin", text: $name)
                                .font(AleoTheme.bodyFont)
                                .padding(AleoTheme.spacingSM)
                                .background(AleoTheme.surfaceElevated)
                                .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusSM))
                        }
                    }

                    // Dosage
                    AleoCard {
                        VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
                            Text("Dosage")
                                .font(AleoTheme.headlineFont)
                                .foregroundStyle(AleoTheme.textPrimary)

                            TextField("e.g., 500mg", text: $dosage)
                                .font(AleoTheme.bodyFont)
                                .padding(AleoTheme.spacingSM)
                                .background(AleoTheme.surfaceElevated)
                                .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusSM))
                        }
                    }

                    // Frequency
                    AleoCard {
                        VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
                            Text("Frequency")
                                .font(AleoTheme.headlineFont)
                                .foregroundStyle(AleoTheme.textPrimary)

                            Picker("Frequency", selection: $frequency) {
                                ForEach(MedicationFrequency.allCases, id: \.rawValue) { freq in
                                    Text(freq.displayName).tag(freq)
                                }
                            }
                            .pickerStyle(.segmented)
                        }
                    }

                    // Time
                    AleoCard {
                        HStack {
                            Text("Time")
                                .font(AleoTheme.headlineFont)
                                .foregroundStyle(AleoTheme.textPrimary)

                            Spacer()

                            DatePicker("", selection: $scheduledTime, displayedComponents: .hourAndMinute)
                                .labelsHidden()
                                .tint(AleoTheme.primaryOrange)
                        }
                    }

                    // Instructions (optional)
                    AleoCard {
                        VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
                            Text("Instructions (Optional)")
                                .font(AleoTheme.headlineFont)
                                .foregroundStyle(AleoTheme.textPrimary)

                            TextField("e.g., Take with food", text: $instructions)
                                .font(AleoTheme.bodyFont)
                                .padding(AleoTheme.spacingSM)
                                .background(AleoTheme.surfaceElevated)
                                .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusSM))
                        }
                    }

                    // Error
                    if let errorMessage {
                        Text(errorMessage)
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.destructive)
                    }

                    // Save Button
                    AleoButton("Save Medication", style: .primary) {
                        saveMedication()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || dosage.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                .padding(AleoTheme.spacingLG)
            }
        }
        .navigationTitle("Add Medication")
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

    private func saveMedication() {
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        let trimmedDosage = dosage.trimmingCharacters(in: .whitespaces)

        guard !trimmedName.isEmpty else {
            errorMessage = "Please enter a medication name."
            return
        }

        guard !trimmedDosage.isEmpty else {
            errorMessage = "Please enter a dosage."
            return
        }

        let medication = MedicationRecord(
            name: trimmedName,
            dosage: trimmedDosage,
            instructions: instructions.isEmpty ? nil : instructions,
            frequency: frequency,
            scheduledTimes: [scheduledTime]
        )

        Task {
            do {
                try await container.healthDataStore.saveMedication(medication)
                dismiss()
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}
