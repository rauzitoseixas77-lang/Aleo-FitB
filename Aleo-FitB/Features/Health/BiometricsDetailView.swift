import SwiftUI
import Charts

struct BiometricsDetailView: View {
    @Environment(AppContainer.self) private var container
    @State private var readings: [BiometricReading] = []
    @State private var selectedType: BiometricType?
    @State private var history: [BiometricReading] = []
    @State private var timeRange: TimeRange = .week

    enum TimeRange: String, CaseIterable, Identifiable {
        case week = "7D"
        case month = "30D"
        case quarter = "90D"

        var id: String { rawValue }

        var days: Int {
            switch self {
            case .week: return 7
            case .month: return 30
            case .quarter: return 90
            }
        }
    }

    var body: some View {
        ZStack {
            AleoTheme.background
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: AleoTheme.spacingLG) {
                    if readings.isEmpty {
                        emptyState
                    } else {
                        biometricCards

                        if selectedType != nil, !history.isEmpty {
                            timeRangePicker
                            historyChart
                        }
                    }
                }
                .padding(AleoTheme.spacingLG)
            }
        }
        .navigationTitle("Biometrics")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            readings = await container.healthDataStore.fetchLatestBiometrics()
        }
    }

    // MARK: - Biometric Cards

    private var biometricCards: some View {
        VStack(spacing: AleoTheme.spacingSM) {
            ForEach(readings) { reading in
                Button {
                    selectedType = reading.type
                    Task {
                        history = await container.healthDataStore.fetchBiometricHistory(
                            type: reading.type,
                            days: timeRange.days
                        )
                    }
                } label: {
                    AleoCard {
                        HStack {
                            Image(systemName: reading.type.icon)
                                .foregroundStyle(AleoTheme.primaryOrange)
                                .font(.system(size: 24))
                                .frame(width: 32)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(reading.type.displayName)
                                    .font(AleoTheme.headlineFont)
                                    .foregroundStyle(AleoTheme.textPrimary)

                                Text(reading.formattedValue)
                                    .font(.system(size: 20, weight: .bold, design: .rounded))
                                    .foregroundStyle(AleoTheme.textPrimary)
                            }

                            Spacer()

                            VStack(alignment: .trailing, spacing: 2) {
                                Text(reading.recordedAt, style: .relative)
                                    .font(AleoTheme.captionFont)
                                    .foregroundStyle(AleoTheme.textTertiary)

                                Text(reading.source.displayName)
                                    .font(AleoTheme.captionFont)
                                    .foregroundStyle(AleoTheme.textTertiary)
                            }

                            if selectedType == reading.type {
                                Image(systemName: "chevron.down")
                                    .foregroundStyle(AleoTheme.primaryOrange)
                                    .font(.system(size: 12))
                            }
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Time Range Picker

    private var timeRangePicker: some View {
        Picker("Time Range", selection: $timeRange) {
            ForEach(TimeRange.allCases) { range in
                Text(range.rawValue).tag(range)
            }
        }
        .pickerStyle(.segmented)
        .onChange(of: timeRange) { _, newRange in
            guard let type = selectedType else { return }
            Task {
                history = await container.healthDataStore.fetchBiometricHistory(
                    type: type,
                    days: newRange.days
                )
            }
        }
    }

    // MARK: - History Chart

    private var historyChart: some View {
        AleoCard {
            VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
                if let type = selectedType {
                    Text("\(type.displayName) - Last \(timeRange.days) Days")
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(AleoTheme.textPrimary)

                    Chart {
                        ForEach(history) { reading in
                            LineMark(
                                x: .value("Date", reading.recordedAt),
                                y: .value("Value", reading.value)
                            )
                            .foregroundStyle(AleoTheme.primaryOrange)
                            .interpolationMethod(.catmullRom)
                        }

                        ForEach(history) { reading in
                            PointMark(
                                x: .value("Date", reading.recordedAt),
                                y: .value("Value", reading.value)
                            )
                            .foregroundStyle(AleoTheme.primaryOrange)
                            .symbolSize(20)
                        }
                    }
                    .frame(height: 200)
                    .chartYAxisLabel(type.unit)

                    // Stats row
                    if !history.isEmpty {
                        HStack(spacing: AleoTheme.spacingLG) {
                            statItem(
                                label: "Avg",
                                value: String(format: "%.0f", history.map(\.value).reduce(0, +) / Double(history.count))
                            )
                            statItem(
                                label: "Min",
                                value: String(format: "%.0f", history.map(\.value).min() ?? 0)
                            )
                            statItem(
                                label: "Max",
                                value: String(format: "%.0f", history.map(\.value).max() ?? 0)
                            )
                        }
                    }
                }
            }
        }
    }

    private func statItem(label: String, value: String) -> some View {
        VStack(spacing: AleoTheme.spacingXS) {
            Text(value)
                .font(AleoTheme.headlineFont)
                .foregroundStyle(AleoTheme.textPrimary)
            Text(label)
                .font(AleoTheme.captionFont)
                .foregroundStyle(AleoTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Empty State

    private var emptyState: some View {
        AleoCard {
            VStack(spacing: AleoTheme.spacingMD) {
                Image(systemName: "heart.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(AleoTheme.textTertiary)

                Text("No Biometric Data")
                    .font(AleoTheme.headlineFont)
                    .foregroundStyle(AleoTheme.textPrimary)

                Text("Connect Apple Health in Settings to sync heart rate, HRV, SpO2, and other biometric data.")
                    .font(AleoTheme.bodyFont)
                    .foregroundStyle(AleoTheme.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(AleoTheme.spacingLG)
        }
    }
}
