import SwiftUI
import Charts
import Foundation

struct ResultsView: View {
    @Environment(AppContainer.self) private var container
    @State private var viewModel: ResultsViewModel

    init(viewModel: ResultsViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        ScrollView {
            VStack(spacing: AleoTheme.spacingLG) {
                // Overall strength score
                overallStrengthCard

                // Trend chart
                strengthTrendChart

                // Category scores
                categoryScores

                progressionSection

                Spacer()
            }
            .padding(AleoTheme.spacingMD)
        }
        .background(AleoTheme.background)
        .onAppear {
            viewModel.load()
        }
    }

    private var overallStrengthCard: some View {
        AleoCard {
            VStack(spacing: AleoTheme.spacingMD) {
                Text("Overall Strength")
                    .font(AleoTheme.headlineFont)
                    .foregroundStyle(AleoTheme.textPrimary)

                Text("\(viewModel.overallStrength)")
                    .font(.system(size: 72, weight: .bold, design: .rounded))
                    .foregroundStyle(AleoTheme.primaryOrange)

                Text("mSTRENGTH SCORE")
                    .font(AleoTheme.captionFont)
                    .foregroundStyle(AleoTheme.textTertiary)
                    .textCase(.uppercase)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, AleoTheme.spacingMD)
        }
    }

    private var strengthTrendChart: some View {
        AleoCard {
            VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
                Text("12-Week Trend")
                    .font(AleoTheme.headlineFont)
                    .foregroundStyle(AleoTheme.textPrimary)

                let data = viewModel.weeklyStrengthData()

                if data.isEmpty || data.allSatisfy({ $0.strength == 0 }) {
                    // No data state
                    Text("Complete workouts to see your strength trend")
                        .font(AleoTheme.bodyFont)
                        .foregroundStyle(AleoTheme.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, AleoTheme.spacingXL)
                } else {
                    Chart(data) { item in
                        BarMark(
                            x: .value("Week", item.week),
                            y: .value("Strength", item.strength)
                        )
                        .foregroundStyle(
                            LinearGradient(
                                colors: [AleoTheme.primaryOrange, AleoTheme.primaryOrange.opacity(0.6)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .cornerRadius(4)
                    }
                    .chartXAxis {
                        AxisMarks(values: .automatic) { _ in
                            AxisValueLabel()
                                .font(AleoTheme.captionFont)
                                .foregroundStyle(AleoTheme.textTertiary)
                        }
                    }
                    .chartYAxis {
                        AxisMarks(position: .leading) { value in
                            AxisGridLine()
                                .foregroundStyle(AleoTheme.surfaceElevated)
                            AxisValueLabel()
                                .font(AleoTheme.captionFont)
                                .foregroundStyle(AleoTheme.textTertiary)
                        }
                    }
                    .frame(height: 150)
                }
            }
        }
    }

    private var categoryScores: some View {
        VStack(spacing: AleoTheme.spacingMD) {
            StrengthScoreCard(
                categoryName: "Push Muscles",
                score: Int(viewModel.strengthScore(for: .push)),
                trend: viewModel.trend(for: .push)
            ) {
                // TODO: Navigate to detail view
            }

            StrengthScoreCard(
                categoryName: "Pull Muscles",
                score: Int(viewModel.strengthScore(for: .pull)),
                trend: viewModel.trend(for: .pull)
            ) {
                // TODO: Navigate to detail view
            }

            StrengthScoreCard(
                categoryName: "Leg Muscles",
                score: Int(viewModel.strengthScore(for: .legs)),
                trend: viewModel.trend(for: .legs)
            ) {
                // TODO: Navigate to detail view
            }
        }
    }

    private var progressionSection: some View {
        VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
            Text("Exercise Progression")
                .font(AleoTheme.headlineFont)
                .foregroundStyle(AleoTheme.textPrimary)

            if viewModel.topProgressionExercises.isEmpty {
                AleoCard {
                    Text("Complete workouts to track max weight, estimated 1RM, and volume trends per exercise.")
                        .font(AleoTheme.bodyFont)
                        .foregroundStyle(AleoTheme.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            } else {
                VStack(spacing: AleoTheme.spacingSM) {
                    ForEach(viewModel.topProgressionExercises) { snapshot in
                        AleoCard {
                            VStack(alignment: .leading, spacing: AleoTheme.spacingXS) {
                                Text(snapshot.exerciseName)
                                    .font(AleoTheme.headlineFont)
                                    .foregroundStyle(AleoTheme.textPrimary)

                                Text("Max: \(Int(snapshot.maxWeight)) \(snapshot.weightUnit)  •  e1RM: \(Int(snapshot.estimatedOneRepMax)) \(snapshot.weightUnit)")
                                    .font(AleoTheme.subheadlineFont)
                                    .foregroundStyle(AleoTheme.textSecondary)

                                let trendText = String(format: "%+.1f", snapshot.volumeTrendPercent)
                                Text("Volume trend: \(trendText)%  •  Last volume: \(Int(snapshot.lastSessionVolume))")
                                    .font(AleoTheme.captionFont)
                                    .foregroundStyle(snapshot.volumeTrendPercent >= 0 ? AleoTheme.success : AleoTheme.destructive)

                                Chart(viewModel.volumeData(for: snapshot)) { point in
                                    BarMark(
                                        x: .value("Session", point.label),
                                        y: .value("Volume", point.volume)
                                    )
                                    .foregroundStyle(
                                        point.label == "Last"
                                        ? AleoTheme.primaryOrange
                                        : AleoTheme.surfaceElevated
                                    )
                                }
                                .chartYAxis {
                                    AxisMarks(position: .leading) { _ in
                                        AxisGridLine().foregroundStyle(AleoTheme.surfaceElevated)
                                    }
                                }
                                .chartXAxis {
                                    AxisMarks { _ in
                                        AxisValueLabel()
                                            .font(AleoTheme.captionFont)
                                            .foregroundStyle(AleoTheme.textTertiary)
                                    }
                                }
                                .frame(height: 110)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
            }
        }
    }
}
