import Foundation
import os

private let logger = Logger(subsystem: "com.aleo.healthcoach", category: "BotContext")

/// Builds a health context string from all data sources for the Bot's system prompt.
/// Respects data provenance — tags each fact with its source.
/// Truncates to fit within a reasonable context window (~4K tokens ≈ ~16K chars).
@MainActor
struct BotContextBuilder {
    private let healthDataStore: any HealthDataProviding
    private static let maxContextLength = 12_000 // ~3K tokens

    init(healthDataStore: any HealthDataProviding) {
        self.healthDataStore = healthDataStore
    }

    /// Build a complete health context string for the bot.
    func buildContext() async -> String {
        var sections: [String] = []

        sections.append(await labsContext())
        sections.append(await biometricsContext())
        sections.append(await medicationsContext())
        sections.append(await workoutContext())
        sections.append(await geneticsContext())

        let combined = sections.filter { !$0.isEmpty }.joined(separator: "\n\n")

        // Truncate if needed
        if combined.count > Self.maxContextLength {
            let truncated = String(combined.prefix(Self.maxContextLength))
            logger.info("Context truncated from \(combined.count) to \(Self.maxContextLength) chars")
            return truncated + "\n[Context truncated due to length]"
        }

        return combined
    }

    // MARK: - Section Builders

    private func labsContext() async -> String {
        let labs = await healthDataStore.fetchLatestLabs(limit: 10)
        guard !labs.isEmpty else { return "[Labs] No lab data available." }

        var lines = ["[Labs - Latest Results]"]
        for lab in labs {
            var line = "- \(lab.testName): \(String(format: "%.1f", lab.value)) \(lab.unit)"
            if lab.status != .normal {
                line += " [\(lab.status.displayName)]"
            }
            if let range = lab.normalRangeDescription {
                line += " (range: \(range))"
            }
            line += " [source: \(lab.source.displayName)]"
            lines.append(line)
        }

        return lines.joined(separator: "\n")
    }

    private func biometricsContext() async -> String {
        let readings = await healthDataStore.fetchLatestBiometrics()
        guard !readings.isEmpty else { return "[Biometrics] No biometric data available." }

        var lines = ["[Biometrics - Latest Readings]"]
        for reading in readings {
            lines.append("- \(reading.type.displayName): \(reading.formattedValue) [source: \(reading.source.displayName)]")
        }

        return lines.joined(separator: "\n")
    }

    private func medicationsContext() async -> String {
        let meds = await healthDataStore.fetchActiveMedications()
        guard !meds.isEmpty else { return "[Medications] No active medications." }

        var lines = ["[Medications - Active (\(meds.count))]"]
        for med in meds {
            var line = "- \(med.name) \(med.dosage), \(med.frequency.displayName)"
            let adherence = med.adherenceRate(days: 7)
            line += " (7-day adherence: \(Int(adherence * 100))%)"
            lines.append(line)
        }

        return lines.joined(separator: "\n")
    }

    private func workoutContext() async -> String {
        let snapshot = await healthDataStore.fetchDashboardSnapshot()
        let ws = snapshot.workoutSummary

        return "[Workouts] This week: \(ws.thisWeekCount)/\(ws.weeklyGoal) workouts. This month: \(ws.totalThisMonth) total."
    }

    private func geneticsContext() async -> String {
        let count = await healthDataStore.geneticVariantCount()
        guard count > 0 else { return "[Genetics] No genetic data imported." }

        let significantVariants = await healthDataStore.fetchGeneticVariants(category: nil)
        let significant = significantVariants.filter { $0.isSignificant }

        var lines = ["[Genetics - \(count) variants imported, \(significant.count) clinically significant]"]
        for variant in significant.prefix(10) {
            if let gene = variant.gene, let significance = variant.clinicalSignificance {
                lines.append("- \(variant.rsid) (\(gene)): \(variant.genotype) — \(significance)")
            }
        }

        return lines.joined(separator: "\n")
    }
}
