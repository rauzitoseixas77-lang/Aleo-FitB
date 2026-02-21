import SwiftUI
import Charts

struct LabsDetailView: View {
    @Environment(AppContainer.self) private var container
    @State private var labs: [LabResult] = []
    @State private var selectedCategory: LabCategory?
    @State private var selectedLab: LabResult?
    @State private var labHistory: [LabResult] = []

    var body: some View {
        ZStack {
            AleoTheme.background
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: AleoTheme.spacingLG) {
                    // Category filter
                    categoryFilter

                    // Results
                    if filteredLabs.isEmpty {
                        emptyState
                    } else {
                        labResultsList
                    }

                    // History chart (if a specific test is selected)
                    if let selectedLab, !labHistory.isEmpty {
                        historyChart(for: selectedLab)
                    }
                }
                .padding(AleoTheme.spacingLG)
            }
        }
        .navigationTitle("Lab Results")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            labs = await container.healthDataStore.fetchLatestLabs(limit: 50)
        }
    }

    private var filteredLabs: [LabResult] {
        guard let category = selectedCategory else { return labs }
        return labs.filter { $0.category == category }
    }

    // MARK: - Category Filter

    private var categoryFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AleoTheme.spacingSM) {
                filterChip(label: "All", isSelected: selectedCategory == nil) {
                    selectedCategory = nil
                }

                ForEach(LabCategory.allCases, id: \.rawValue) { category in
                    let count = labs.filter { $0.category == category }.count
                    if count > 0 {
                        filterChip(
                            label: category.displayName,
                            isSelected: selectedCategory == category
                        ) {
                            selectedCategory = category
                        }
                    }
                }
            }
        }
    }

    private func filterChip(label: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(AleoTheme.captionFont)
                .foregroundStyle(isSelected ? .white : AleoTheme.textSecondary)
                .padding(.horizontal, AleoTheme.spacingSM)
                .padding(.vertical, AleoTheme.spacingXS)
                .background(isSelected ? AleoTheme.primaryOrange : AleoTheme.surfaceElevated)
                .clipShape(Capsule())
        }
    }

    // MARK: - Lab Results List

    private var labResultsList: some View {
        VStack(spacing: AleoTheme.spacingSM) {
            ForEach(filteredLabs.sorted(by: { $0.collectedAt > $1.collectedAt })) { lab in
                labRow(lab)
            }
        }
    }

    private func labRow(_ lab: LabResult) -> some View {
        Button {
            selectedLab = lab
            Task {
                labHistory = await container.healthDataStore.fetchLabHistory(
                    for: lab.testName,
                    days: 365
                )
            }
        } label: {
            AleoCard {
                VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
                    HStack {
                        Circle()
                            .fill(statusColor(lab.status))
                            .frame(width: 10, height: 10)

                        Text(lab.testName)
                            .font(AleoTheme.headlineFont)
                            .foregroundStyle(AleoTheme.textPrimary)

                        Spacer()

                        Text(lab.category.displayName)
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textTertiary)
                    }

                    HStack(alignment: .firstTextBaseline) {
                        Text(String(format: "%.1f", lab.value))
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundStyle(statusColor(lab.status))

                        Text(lab.unit)
                            .font(AleoTheme.bodyFont)
                            .foregroundStyle(AleoTheme.textSecondary)

                        Spacer()

                        if let rangeDesc = lab.normalRangeDescription {
                            Text("Range: \(rangeDesc)")
                                .font(AleoTheme.captionFont)
                                .foregroundStyle(AleoTheme.textTertiary)
                        }
                    }

                    HStack {
                        Text(lab.collectedAt, style: .date)
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textTertiary)

                        Spacer()

                        Text(lab.source.displayName)
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textTertiary)
                    }
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - History Chart

    private func historyChart(for lab: LabResult) -> some View {
        AleoCard {
            VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
                Text("\(lab.testName) History")
                    .font(AleoTheme.headlineFont)
                    .foregroundStyle(AleoTheme.textPrimary)

                Chart {
                    ForEach(labHistory) { result in
                        LineMark(
                            x: .value("Date", result.collectedAt),
                            y: .value("Value", result.value)
                        )
                        .foregroundStyle(AleoTheme.primaryOrange)

                        PointMark(
                            x: .value("Date", result.collectedAt),
                            y: .value("Value", result.value)
                        )
                        .foregroundStyle(statusColor(result.status))
                    }

                    // Normal range band
                    if let low = lab.normalRangeLow, let high = lab.normalRangeHigh {
                        RectangleMark(
                            yStart: .value("Low", low),
                            yEnd: .value("High", high)
                        )
                        .foregroundStyle(AleoTheme.success.opacity(0.1))
                    }
                }
                .frame(height: 200)
                .chartYAxisLabel(lab.unit)
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        AleoCard {
            VStack(spacing: AleoTheme.spacingMD) {
                Image(systemName: "testtube.2")
                    .font(.system(size: 48))
                    .foregroundStyle(AleoTheme.textTertiary)

                Text("No Lab Results")
                    .font(AleoTheme.headlineFont)
                    .foregroundStyle(AleoTheme.textPrimary)

                Text("Import lab results via Settings → Data Sources → Lab Results")
                    .font(AleoTheme.bodyFont)
                    .foregroundStyle(AleoTheme.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(AleoTheme.spacingLG)
        }
    }

    // MARK: - Helpers

    private func statusColor(_ status: LabStatus) -> Color {
        switch status {
        case .normal: return AleoTheme.success
        case .low, .high: return AleoTheme.warning
        case .critical: return AleoTheme.destructive
        }
    }
}
