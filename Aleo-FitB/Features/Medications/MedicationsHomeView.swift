import SwiftUI
import SwiftData

struct MedicationsHomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(AppContainer.self) private var container
    @Query(filter: #Predicate<MedicationRecord> { $0.isActive }, sort: \MedicationRecord.name)
    private var activeMedications: [MedicationRecord]

    @State private var showAddMedication = false

    var body: some View {
        NavigationStack {
            ZStack {
                AleoTheme.background
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: AleoTheme.spacingLG) {
                        if activeMedications.isEmpty {
                            emptyState
                        } else {
                            todayScheduleSection
                            adherenceSummary
                            medicationListSection
                        }
                    }
                    .padding(AleoTheme.spacingLG)
                }
            }
            .navigationTitle("Medications")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddMedication = true
                    } label: {
                        Image(systemName: "plus")
                            .foregroundStyle(AleoTheme.primaryOrange)
                    }
                }
            }
            .sheet(isPresented: $showAddMedication) {
                NavigationStack {
                    AddMedicationView()
                }
            }
        }
    }

    // MARK: - Today's Schedule

    private var todayScheduleSection: some View {
        VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
            Text("Today's Schedule")
                .font(AleoTheme.headlineFont)
                .foregroundStyle(AleoTheme.textPrimary)

            let todayMeds = activeMedications.filter { $0.isDueToday }

            if todayMeds.isEmpty {
                AleoCard {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(AleoTheme.success)
                        Text("No medications scheduled for today")
                            .font(AleoTheme.bodyFont)
                            .foregroundStyle(AleoTheme.textSecondary)
                    }
                }
            } else {
                ForEach(todayMeds) { medication in
                    todayMedicationCard(medication)
                }
            }
        }
    }

    private func todayMedicationCard(_ medication: MedicationRecord) -> some View {
        AleoCard {
            VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(medication.name)
                            .font(AleoTheme.headlineFont)
                            .foregroundStyle(AleoTheme.textPrimary)
                        Text(medication.dosage)
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textSecondary)
                    }

                    Spacer()

                    Text(medication.frequency.displayName)
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textTertiary)
                }

                if let instructions = medication.instructions, !instructions.isEmpty {
                    Text(instructions)
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textTertiary)
                }

                Divider().background(AleoTheme.surfaceElevated)

                // Quick dose actions
                HStack(spacing: AleoTheme.spacingMD) {
                    doseButton(medication: medication, status: .taken, label: "Taken", icon: "checkmark.circle.fill", color: AleoTheme.success)
                    doseButton(medication: medication, status: .skipped, label: "Skip", icon: "xmark.circle.fill", color: AleoTheme.textSecondary)
                    doseButton(medication: medication, status: .delayed, label: "Later", icon: "clock.fill", color: AleoTheme.warning)
                }
            }
        }
    }

    private func doseButton(medication: MedicationRecord, status: DoseStatus, label: String, icon: String, color: Color) -> some View {
        Button {
            recordDose(for: medication, status: status)
        } label: {
            HStack(spacing: AleoTheme.spacingXS) {
                Image(systemName: icon)
                    .font(.system(size: 14))
                Text(label)
                    .font(AleoTheme.captionFont)
            }
            .foregroundStyle(color)
            .frame(maxWidth: .infinity)
            .padding(.vertical, AleoTheme.spacingXS)
            .background(color.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusSM))
        }
    }

    // MARK: - Adherence Summary

    private var adherenceSummary: some View {
        AleoCard {
            VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
                Text("Weekly Adherence")
                    .font(AleoTheme.headlineFont)
                    .foregroundStyle(AleoTheme.textPrimary)

                let overallAdherence = activeMedications.isEmpty ? 0.0 :
                    activeMedications.reduce(0.0) { $0 + $1.adherenceRate(days: 7) } / Double(activeMedications.count)

                HStack {
                    Text("\(Int(overallAdherence * 100))%")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundStyle(adherenceColor(overallAdherence))

                    Spacer()

                    VStack(alignment: .trailing, spacing: 2) {
                        Text("\(activeMedications.count) active")
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textSecondary)
                        Text("Last 7 days")
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textTertiary)
                    }
                }

                // Per-medication adherence bars
                ForEach(activeMedications) { medication in
                    HStack {
                        Text(medication.name)
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textSecondary)
                            .frame(width: 100, alignment: .leading)

                        GeometryReader { geometry in
                            let rate = medication.adherenceRate(days: 7)
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(AleoTheme.surfaceElevated)
                                    .frame(height: 8)

                                RoundedRectangle(cornerRadius: 4)
                                    .fill(adherenceColor(rate))
                                    .frame(width: geometry.size.width * rate, height: 8)
                            }
                        }
                        .frame(height: 8)

                        Text("\(Int(medication.adherenceRate(days: 7) * 100))%")
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textTertiary)
                            .frame(width: 40, alignment: .trailing)
                    }
                }
            }
        }
    }

    // MARK: - Medication List

    private var medicationListSection: some View {
        VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
            Text("All Medications")
                .font(AleoTheme.headlineFont)
                .foregroundStyle(AleoTheme.textPrimary)

            ForEach(activeMedications) { medication in
                NavigationLink {
                    MedicationDetailView(medication: medication)
                } label: {
                    AleoCard {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(medication.name)
                                    .font(AleoTheme.headlineFont)
                                    .foregroundStyle(AleoTheme.textPrimary)
                                Text("\(medication.dosage) · \(medication.frequency.displayName)")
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
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: AleoTheme.spacingLG) {
            Spacer()

            Image(systemName: "pills")
                .font(.system(size: 64))
                .foregroundStyle(AleoTheme.textTertiary)

            Text("No Medications")
                .font(AleoTheme.titleFont)
                .foregroundStyle(AleoTheme.textPrimary)

            Text("Add your medications to track doses, set reminders, and monitor adherence.")
                .font(AleoTheme.bodyFont)
                .foregroundStyle(AleoTheme.textSecondary)
                .multilineTextAlignment(.center)

            AleoButton("Add Medication", style: .primary) {
                showAddMedication = true
            }

            Spacer()
        }
        .padding(.horizontal, AleoTheme.spacingLG)
    }

    // MARK: - Helpers

    private func recordDose(for medication: MedicationRecord, status: DoseStatus) {
        let dose = MedicationDose(
            status: status,
            scheduledAt: Date(),
            recordedAt: Date(),
            medication: medication
        )
        Task {
            try? await container.healthDataStore.recordDose(dose)
        }
    }

    private func adherenceColor(_ rate: Double) -> Color {
        if rate >= 0.8 { return AleoTheme.success }
        if rate >= 0.5 { return AleoTheme.warning }
        return AleoTheme.destructive
    }
}
