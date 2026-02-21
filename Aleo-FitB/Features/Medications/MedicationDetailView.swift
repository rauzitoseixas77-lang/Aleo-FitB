import SwiftUI
import SwiftData

struct MedicationDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    let medication: MedicationRecord

    @State private var showDeactivateConfirm = false

    var body: some View {
        ZStack {
            AleoTheme.background
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: AleoTheme.spacingLG) {
                    // Header
                    AleoCard {
                        VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
                            HStack {
                                Image(systemName: "pills.fill")
                                    .foregroundStyle(AleoTheme.primaryOrange)
                                    .font(.system(size: 32))

                                Spacer()

                                Text(medication.isActive ? "Active" : "Inactive")
                                    .font(AleoTheme.captionFont)
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, AleoTheme.spacingSM)
                                    .padding(.vertical, AleoTheme.spacingXS)
                                    .background(medication.isActive ? AleoTheme.success : AleoTheme.textTertiary)
                                    .clipShape(Capsule())
                            }

                            Text(medication.name)
                                .font(AleoTheme.titleFont)
                                .foregroundStyle(AleoTheme.textPrimary)

                            Text(medication.dosage)
                                .font(AleoTheme.headlineFont)
                                .foregroundStyle(AleoTheme.textSecondary)

                            if let instructions = medication.instructions, !instructions.isEmpty {
                                Text(instructions)
                                    .font(AleoTheme.bodyFont)
                                    .foregroundStyle(AleoTheme.textSecondary)
                            }
                        }
                    }

                    // Details
                    AleoCard {
                        VStack(spacing: AleoTheme.spacingSM) {
                            detailRow(label: "Frequency", value: medication.frequency.displayName)
                            Divider().background(AleoTheme.surfaceElevated)
                            detailRow(label: "Started", value: medication.startedAt.formatted(date: .abbreviated, time: .omitted))
                            if let endedAt = medication.endedAt {
                                Divider().background(AleoTheme.surfaceElevated)
                                detailRow(label: "Ended", value: endedAt.formatted(date: .abbreviated, time: .omitted))
                            }
                        }
                    }

                    // Adherence
                    AleoCard {
                        VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
                            Text("Adherence")
                                .font(AleoTheme.headlineFont)
                                .foregroundStyle(AleoTheme.textPrimary)

                            HStack(spacing: AleoTheme.spacingLG) {
                                adherenceColumn(label: "7 Days", rate: medication.adherenceRate(days: 7))
                                adherenceColumn(label: "30 Days", rate: medication.adherenceRate(days: 30))
                            }
                        }
                    }

                    // Recent Dose History
                    AleoCard {
                        VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
                            Text("Recent Doses")
                                .font(AleoTheme.headlineFont)
                                .foregroundStyle(AleoTheme.textPrimary)

                            let recentDoses = medication.doses
                                .sorted { $0.scheduledAt > $1.scheduledAt }
                                .prefix(10)

                            if recentDoses.isEmpty {
                                Text("No doses recorded yet")
                                    .font(AleoTheme.bodyFont)
                                    .foregroundStyle(AleoTheme.textTertiary)
                            } else {
                                ForEach(Array(recentDoses)) { dose in
                                    doseRow(dose)
                                }
                            }
                        }
                    }

                    // Actions
                    if medication.isActive {
                        Button {
                            showDeactivateConfirm = true
                        } label: {
                            Text("Deactivate Medication")
                                .font(AleoTheme.headlineFont)
                                .foregroundStyle(AleoTheme.destructive)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, AleoTheme.spacingMD)
                                .background(AleoTheme.destructive.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))
                        }
                    }
                }
                .padding(AleoTheme.spacingLG)
            }
        }
        .navigationTitle(medication.name)
        .navigationBarTitleDisplayMode(.inline)
        .alert("Deactivate Medication?", isPresented: $showDeactivateConfirm) {
            Button("Cancel", role: .cancel) { }
            Button("Deactivate", role: .destructive) {
                medication.isActive = false
                medication.endedAt = Date()
                modelContext.saveQuietly()
                dismiss()
            }
        } message: {
            Text("This will stop reminders for \(medication.name). You can reactivate it later.")
        }
    }

    private func detailRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(AleoTheme.bodyFont)
                .foregroundStyle(AleoTheme.textSecondary)
            Spacer()
            Text(value)
                .font(AleoTheme.bodyFont)
                .foregroundStyle(AleoTheme.textPrimary)
        }
    }

    private func adherenceColumn(label: String, rate: Double) -> some View {
        VStack(spacing: AleoTheme.spacingXS) {
            Text("\(Int(rate * 100))%")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(adherenceColor(rate))
            Text(label)
                .font(AleoTheme.captionFont)
                .foregroundStyle(AleoTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }

    private func doseRow(_ dose: MedicationDose) -> some View {
        HStack {
            Image(systemName: dose.statusEnum.icon)
                .foregroundStyle(doseStatusColor(dose.statusEnum))
                .font(.system(size: 16))

            Text(dose.scheduledAt.formatted(date: .abbreviated, time: .shortened))
                .font(AleoTheme.bodyFont)
                .foregroundStyle(AleoTheme.textPrimary)

            Spacer()

            Text(dose.statusEnum.displayName)
                .font(AleoTheme.captionFont)
                .foregroundStyle(doseStatusColor(dose.statusEnum))
        }
    }

    private func adherenceColor(_ rate: Double) -> Color {
        if rate >= 0.8 { return AleoTheme.success }
        if rate >= 0.5 { return AleoTheme.warning }
        return AleoTheme.destructive
    }

    private func doseStatusColor(_ status: DoseStatus) -> Color {
        switch status {
        case .taken: return AleoTheme.success
        case .skipped: return AleoTheme.textTertiary
        case .delayed: return AleoTheme.warning
        }
    }
}
