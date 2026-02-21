import SwiftUI
import SwiftData

/// Real Health Dashboard view — replaces `HealthDashboardPlaceholderView`.
/// Uses `HealthDataStore.fetchDashboardSnapshot()` for eager-loaded data (Issue 16).
struct HealthDashboardView: View {
    @Environment(AppContainer.self) private var container
    @State private var snapshot: HealthDashboardSnapshot = .empty
    @State private var isLoading = true

    var body: some View {
        ScrollView {
            VStack(spacing: AleoTheme.spacingLG) {
                // Alerts section (if any)
                if !snapshot.labAlerts.isEmpty {
                    alertsSection
                }

                // Main grid
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: AleoTheme.spacingMD) {
                    workoutCard
                    medicationCard
                }

                // Full-width cards
                labsCard
                biometricsCard
                bodyCompositionCard
                sleepCard
                geneticsCard
            }
            .padding(AleoTheme.spacingLG)
        }
        .overlay {
            if isLoading {
                ProgressView()
                    .tint(AleoTheme.primaryOrange)
            }
        }
        .refreshable {
            await loadSnapshot()
        }
        .task {
            await loadSnapshot()
        }
    }

    private func loadSnapshot() async {
        isLoading = true
        snapshot = await container.healthDataStore.fetchDashboardSnapshot()
        isLoading = false
    }

    // MARK: - Alerts

    private var alertsSection: some View {
        VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(AleoTheme.warning)
                Text("Attention Needed")
                    .font(AleoTheme.headlineFont)
                    .foregroundStyle(AleoTheme.textPrimary)
            }

            ForEach(snapshot.labAlerts) { alert in
                AleoCard {
                    VStack(alignment: .leading, spacing: AleoTheme.spacingXS) {
                        HStack {
                            statusDot(alert.status)
                            Text(alert.testName)
                                .font(AleoTheme.headlineFont)
                                .foregroundStyle(AleoTheme.textPrimary)
                            Spacer()
                            Text("\(String(format: "%.1f", alert.value)) \(alert.unit)")
                                .font(AleoTheme.subheadlineFont)
                                .foregroundStyle(statusColor(alert.status))
                        }

                        Text(alert.explanation)
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textSecondary)
                    }
                }
            }
        }
    }

    // MARK: - Workout Card

    private var workoutCard: some View {
        NavigationLink(value: HealthRoute.workoutHistory(sessionId: "")) {
            DashboardCard(
                icon: "figure.strengthtraining.traditional",
                title: "Workouts",
                primaryValue: "\(snapshot.workoutSummary.thisWeekCount)/\(snapshot.workoutSummary.weeklyGoal)",
                subtitle: "This week",
                secondaryText: "\(snapshot.workoutSummary.totalThisMonth) this month",
                accentColor: AleoTheme.primaryOrange
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Medication Card

    private var medicationCard: some View {
        DashboardCard(
            icon: "pills",
            title: "Medications",
            primaryValue: snapshot.activeMedicationCount > 0
                ? "\(snapshot.activeMedicationCount)"
                : "--",
            subtitle: "Active",
            secondaryText: snapshot.medicationAdherence.map {
                "Adherence: \(Int($0 * 100))%"
            } ?? "No data",
            accentColor: AleoTheme.success
        )
    }

    // MARK: - Labs Card

    private var labsCard: some View {
        NavigationLink(value: HealthRoute.labs) {
            AleoCard {
                VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
                    HStack {
                        Image(systemName: "testtube.2")
                            .foregroundStyle(AleoTheme.primaryOrange)
                            .font(.system(size: 20))
                        Text("Lab Results")
                            .font(AleoTheme.headlineFont)
                            .foregroundStyle(AleoTheme.textPrimary)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundStyle(AleoTheme.textTertiary)
                            .font(.system(size: 14))
                    }

                    if snapshot.latestLabs.isEmpty {
                        noDataRow(text: "Import lab results in Settings")
                    } else {
                        ForEach(snapshot.latestLabs.prefix(3)) { lab in
                            HStack {
                                statusDot(lab.status)
                                Text(lab.testName)
                                    .font(AleoTheme.bodyFont)
                                    .foregroundStyle(AleoTheme.textPrimary)
                                Spacer()
                                Text("\(String(format: "%.1f", lab.value)) \(lab.unit)")
                                    .font(AleoTheme.subheadlineFont)
                                    .foregroundStyle(statusColor(lab.status))
                            }
                        }

                        if snapshot.latestLabs.count > 3 {
                            Text("+ \(snapshot.latestLabs.count - 3) more")
                                .font(AleoTheme.captionFont)
                                .foregroundStyle(AleoTheme.textTertiary)
                        }
                    }
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Biometrics Card

    private var biometricsCard: some View {
        NavigationLink(value: HealthRoute.biometrics) {
            AleoCard {
                VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
                    HStack {
                        Image(systemName: "heart.fill")
                            .foregroundStyle(AleoTheme.primaryOrange)
                            .font(.system(size: 20))
                        Text("Biometrics")
                            .font(AleoTheme.headlineFont)
                            .foregroundStyle(AleoTheme.textPrimary)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundStyle(AleoTheme.textTertiary)
                            .font(.system(size: 14))
                    }

                    if snapshot.biometricSummary.isEmpty {
                        noDataRow(text: "Connect Apple Health to see biometrics")
                    } else {
                        ForEach(snapshot.biometricSummary) { item in
                            HStack {
                                Image(systemName: item.type.icon)
                                    .foregroundStyle(AleoTheme.textSecondary)
                                    .font(.system(size: 14))
                                    .frame(width: 20)

                                Text(item.type.displayName)
                                    .font(AleoTheme.bodyFont)
                                    .foregroundStyle(AleoTheme.textPrimary)

                                Spacer()

                                Text("\(Int(item.latestValue)) \(item.unit)")
                                    .font(AleoTheme.subheadlineFont)
                                    .foregroundStyle(AleoTheme.textPrimary)

                                Image(systemName: item.trend.icon)
                                    .foregroundStyle(trendColor(item.trend))
                                    .font(.system(size: 12))
                            }
                        }
                    }
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Body Composition Card

    private var bodyCompositionCard: some View {
        NavigationLink(value: HealthRoute.bodyComposition) {
            AleoCard {
                VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
                    HStack {
                        Image(systemName: "figure.stand")
                            .foregroundStyle(AleoTheme.primaryOrange)
                            .font(.system(size: 20))
                        Text("Body Composition")
                            .font(AleoTheme.headlineFont)
                            .foregroundStyle(AleoTheme.textPrimary)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundStyle(AleoTheme.textTertiary)
                            .font(.system(size: 14))
                    }

                    HStack(spacing: AleoTheme.spacingLG) {
                        statColumn(
                            label: "Weight",
                            value: snapshot.bodyComposition.weight.map {
                                "\(String(format: "%.1f", $0)) \(snapshot.bodyComposition.weightUnit)"
                            } ?? "--"
                        )

                        statColumn(
                            label: "BMI",
                            value: snapshot.bodyComposition.bmi.map {
                                String(format: "%.1f", $0)
                            } ?? "--"
                        )

                        statColumn(
                            label: "Body Fat",
                            value: snapshot.bodyComposition.bodyFat.map {
                                "\(String(format: "%.1f", $0))%"
                            } ?? "--"
                        )
                    }
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Sleep Card

    private var sleepCard: some View {
        NavigationLink(value: HealthRoute.sleep) {
            AleoCard {
                HStack {
                    Image(systemName: "bed.double.fill")
                        .foregroundStyle(AleoTheme.primaryOrange)
                        .font(.system(size: 20))

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Sleep")
                            .font(AleoTheme.headlineFont)
                            .foregroundStyle(AleoTheme.textPrimary)
                        Text(snapshot.sleepScore != nil
                            ? "Score: \(Int(snapshot.sleepScore!))%"
                            : "Connect Apple Health for sleep data"
                        )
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

    // MARK: - Genetics Card

    private var geneticsCard: some View {
        AleoCard {
            HStack {
                Image(systemName: "dna")
                    .foregroundStyle(AleoTheme.primaryOrange)
                    .font(.system(size: 20))

                VStack(alignment: .leading, spacing: 2) {
                    Text("Genetic Profile")
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(AleoTheme.textPrimary)
                    Text(snapshot.geneticVariantCount > 0
                        ? "\(snapshot.geneticVariantCount.formatted()) variants imported"
                        : "Import genetic data in Settings"
                    )
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textSecondary)
                }

                Spacer()
            }
        }
    }

    // MARK: - Helpers

    private func statusDot(_ status: LabStatus) -> some View {
        Circle()
            .fill(statusColor(status))
            .frame(width: 8, height: 8)
    }

    private func statusColor(_ status: LabStatus) -> Color {
        switch status {
        case .normal: return AleoTheme.success
        case .low, .high: return AleoTheme.warning
        case .critical: return AleoTheme.destructive
        }
    }

    private func trendColor(_ trend: TrendDirection) -> Color {
        switch trend {
        case .up: return AleoTheme.success
        case .down: return AleoTheme.destructive
        case .stable: return AleoTheme.textSecondary
        }
    }

    private func noDataRow(text: String) -> some View {
        HStack {
            Image(systemName: "plus.circle.dashed")
                .foregroundStyle(AleoTheme.textTertiary)
                .font(.system(size: 16))
            Text(text)
                .font(AleoTheme.captionFont)
                .foregroundStyle(AleoTheme.textTertiary)
        }
    }

    private func statColumn(label: String, value: String) -> some View {
        VStack(spacing: AleoTheme.spacingXS) {
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(AleoTheme.textPrimary)
            Text(label)
                .font(AleoTheme.captionFont)
                .foregroundStyle(AleoTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Dashboard Card Component

struct DashboardCard: View {
    let icon: String
    let title: String
    let primaryValue: String
    let subtitle: String
    let secondaryText: String
    let accentColor: Color

    var body: some View {
        AleoCard {
            VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
                Image(systemName: icon)
                    .foregroundStyle(accentColor)
                    .font(.system(size: 20))

                Text(primaryValue)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(AleoTheme.textPrimary)

                Text(subtitle)
                    .font(AleoTheme.captionFont)
                    .foregroundStyle(AleoTheme.textSecondary)
                    .textCase(.uppercase)

                Text(secondaryText)
                    .font(AleoTheme.captionFont)
                    .foregroundStyle(AleoTheme.textTertiary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
