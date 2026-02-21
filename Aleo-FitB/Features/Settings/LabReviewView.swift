import SwiftUI

struct LabReviewView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var extractedValues: [ExtractedLabValue]
    let onSave: ([ExtractedLabValue], Date) -> Void

    @State private var collectedDate: Date = Date()
    @State private var editingValueId: String?

    var body: some View {
        ZStack {
            AleoTheme.background
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: AleoTheme.spacingLG) {
                    summaryHeader

                    dateSection

                    // Extracted Values
                    VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
                        Text("Extracted Results (\(extractedValues.count))")
                            .font(AleoTheme.headlineFont)
                            .foregroundStyle(AleoTheme.textPrimary)

                        if extractedValues.isEmpty {
                            AleoCard {
                                Text("No lab values were extracted. Try a clearer image or enter values manually.")
                                    .font(AleoTheme.bodyFont)
                                    .foregroundStyle(AleoTheme.textSecondary)
                                    .multilineTextAlignment(.center)
                                    .frame(maxWidth: .infinity)
                            }
                        } else {
                            ForEach($extractedValues) { $value in
                                labValueCard(value: $value)
                            }
                        }
                    }

                    if !extractedValues.isEmpty {
                        actionsSection
                    }
                }
                .padding(AleoTheme.spacingLG)
            }
        }
        .navigationTitle("Review Results")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Summary Header

    private var summaryHeader: some View {
        AleoCard {
            VStack(spacing: AleoTheme.spacingSM) {
                HStack(spacing: AleoTheme.spacingLG) {
                    confidenceSummary(level: .high, count: extractedValues.filter { $0.confidenceLevel == .high }.count)
                    confidenceSummary(level: .medium, count: extractedValues.filter { $0.confidenceLevel == .medium }.count)
                    confidenceSummary(level: .low, count: extractedValues.filter { $0.confidenceLevel == .low }.count)
                }

                Text("Review and correct any values before saving. Low confidence items may need manual correction.")
                    .font(AleoTheme.captionFont)
                    .foregroundStyle(AleoTheme.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private func confidenceSummary(level: ExtractedLabValue.ConfidenceLevel, count: Int) -> some View {
        VStack(spacing: AleoTheme.spacingXS) {
            Circle()
                .fill(confidenceColor(level))
                .frame(width: 12, height: 12)

            Text("\(count)")
                .font(AleoTheme.headlineFont)
                .foregroundStyle(AleoTheme.textPrimary)

            Text(level.displayName)
                .font(AleoTheme.captionFont)
                .foregroundStyle(AleoTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Date Section

    private var dateSection: some View {
        AleoCard {
            HStack {
                Image(systemName: "calendar")
                    .foregroundStyle(AleoTheme.primaryOrange)
                    .font(.system(size: 20))

                VStack(alignment: .leading, spacing: 2) {
                    Text("Collection Date")
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(AleoTheme.textPrimary)
                    Text("When were these labs drawn?")
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textSecondary)
                }

                Spacer()

                DatePicker("", selection: $collectedDate, displayedComponents: .date)
                    .labelsHidden()
                    .tint(AleoTheme.primaryOrange)
            }
        }
    }

    // MARK: - Lab Value Card

    private func labValueCard(value: Binding<ExtractedLabValue>) -> some View {
        let isEditing = editingValueId == value.wrappedValue.id

        return AleoCard {
            VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
                // Header row
                HStack {
                    // Confidence indicator
                    Circle()
                        .fill(confidenceColor(value.wrappedValue.confidenceLevel))
                        .frame(width: 8, height: 8)

                    // Status badge
                    statusBadge(value.wrappedValue.status)

                    Spacer()

                    // Category
                    Text(value.wrappedValue.category.displayName)
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textTertiary)

                    // Edit toggle
                    Button {
                        withAnimation {
                            editingValueId = isEditing ? nil : value.wrappedValue.id
                        }
                    } label: {
                        Image(systemName: isEditing ? "checkmark.circle.fill" : "pencil.circle")
                            .foregroundStyle(isEditing ? AleoTheme.success : AleoTheme.textSecondary)
                    }
                }

                // Test name
                if isEditing {
                    TextField("Test Name", text: value.testName)
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(AleoTheme.textPrimary)
                        .textFieldStyle(.roundedBorder)
                } else {
                    Text(value.wrappedValue.testName)
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(AleoTheme.textPrimary)
                }

                // Value + unit
                HStack {
                    if isEditing {
                        TextField("Value", value: value.value, format: .number)
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundStyle(statusColor(value.wrappedValue.status))
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 100)

                        TextField("Unit", text: value.unit)
                            .font(AleoTheme.bodyFont)
                            .foregroundStyle(AleoTheme.textSecondary)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 80)
                    } else {
                        Text(String(format: "%.1f", value.wrappedValue.value))
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundStyle(statusColor(value.wrappedValue.status))

                        Text(value.wrappedValue.unit)
                            .font(AleoTheme.bodyFont)
                            .foregroundStyle(AleoTheme.textSecondary)
                    }

                    Spacer()

                    // Normal range
                    if let low = value.wrappedValue.normalRangeLow,
                       let high = value.wrappedValue.normalRangeHigh {
                        Text("Range: \(String(format: "%.1f", low))-\(String(format: "%.1f", high))")
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textTertiary)
                    }
                }

                // Confidence
                HStack(spacing: AleoTheme.spacingXS) {
                    Text("Confidence: \(Int(value.wrappedValue.confidence * 100))%")
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textTertiary)
                }
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD)
                .stroke(
                    value.wrappedValue.confidenceLevel == .low ? AleoTheme.warning.opacity(0.5) : Color.clear,
                    lineWidth: 1
                )
        )
    }

    // MARK: - Actions

    private var actionsSection: some View {
        VStack(spacing: AleoTheme.spacingMD) {
            AleoButton("Confirm & Save", style: .primary) {
                onSave(extractedValues, collectedDate)
                dismiss()
            }

            Button {
                dismiss()
            } label: {
                Text("Discard")
                    .font(AleoTheme.headlineFont)
                    .foregroundStyle(AleoTheme.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AleoTheme.spacingMD)
            }
        }
    }

    // MARK: - Helpers

    private func confidenceColor(_ level: ExtractedLabValue.ConfidenceLevel) -> Color {
        switch level {
        case .high: return AleoTheme.success
        case .medium: return AleoTheme.warning
        case .low: return AleoTheme.destructive
        }
    }

    private func statusColor(_ status: LabStatus) -> Color {
        switch status {
        case .normal: return AleoTheme.textPrimary
        case .low: return AleoTheme.warning
        case .high: return AleoTheme.warning
        case .critical: return AleoTheme.destructive
        }
    }

    private func statusBadge(_ status: LabStatus) -> some View {
        Text(status.displayName)
            .font(.system(size: 10, weight: .semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(statusColor(status))
            .clipShape(Capsule())
    }
}
