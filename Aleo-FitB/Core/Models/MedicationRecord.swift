import Foundation
import SwiftData

@Model
final class MedicationRecord {
    @Attribute(.unique) var id: String
    var name: String
    var dosage: String
    var instructions: String?
    var frequencyRaw: String
    var scheduledTimes: [Date]
    var scheduledDays: [Int]?
    var isActive: Bool
    var startedAt: Date
    var endedAt: Date?

    @Relationship(deleteRule: .cascade, inverse: \MedicationDose.medication)
    var doses: [MedicationDose]

    // MARK: - Computed Enum Accessors

    var frequency: MedicationFrequency {
        get { MedicationFrequency(rawValue: frequencyRaw) ?? .daily }
        set { frequencyRaw = newValue.rawValue }
    }

    // MARK: - Computed Helpers

    /// Short description combining name and dosage (e.g., "Metformin 500mg").
    var shortDescription: String {
        "\(name) \(dosage)"
    }

    /// Whether this medication should show in today's schedule.
    var isDueToday: Bool {
        guard isActive else { return false }
        if frequency == .asNeeded { return false }

        if let days = scheduledDays {
            let todayWeekday = Calendar.current.component(.weekday, from: Date())
            return days.contains(todayWeekday)
        }
        return true // Daily or multi-daily
    }

    /// Adherence rate over the last N days (0.0 - 1.0).
    func adherenceRate(days: Int = 7) -> Double {
        let calendar = Calendar.current
        guard let startDate = calendar.date(byAdding: .day, value: -days, to: Date()) else { return 0 }

        let recentDoses = doses.filter { $0.scheduledAt >= startDate }
        guard !recentDoses.isEmpty else { return 0 }

        let takenCount = recentDoses.filter { $0.statusEnum == .taken }.count
        return Double(takenCount) / Double(recentDoses.count)
    }

    // MARK: - Init

    init(
        id: String = UUID().uuidString,
        name: String,
        dosage: String,
        instructions: String? = nil,
        frequency: MedicationFrequency = .daily,
        scheduledTimes: [Date] = [],
        scheduledDays: [Int]? = nil,
        isActive: Bool = true,
        startedAt: Date = Date(),
        endedAt: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.dosage = dosage
        self.instructions = instructions
        self.frequencyRaw = frequency.rawValue
        self.scheduledTimes = scheduledTimes
        self.scheduledDays = scheduledDays
        self.isActive = isActive
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.doses = []
    }
}
