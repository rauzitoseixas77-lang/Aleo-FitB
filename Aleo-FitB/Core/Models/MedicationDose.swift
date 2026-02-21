import Foundation
import SwiftData

@Model
final class MedicationDose {
    @Attribute(.unique) var id: String
    var statusRaw: String
    var scheduledAt: Date
    var recordedAt: Date?
    var notes: String?
    var medication: MedicationRecord?

    // MARK: - Computed Enum Accessors

    var statusEnum: DoseStatus {
        get { DoseStatus(rawValue: statusRaw) ?? .taken }
        set { statusRaw = newValue.rawValue }
    }

    // MARK: - Computed Helpers

    /// Whether this dose was recorded (taken, skipped, or delayed).
    var isRecorded: Bool {
        recordedAt != nil
    }

    /// Whether this dose is overdue (scheduled in the past and not yet recorded).
    var isOverdue: Bool {
        !isRecorded && scheduledAt < Date()
    }

    // MARK: - Init

    init(
        id: String = UUID().uuidString,
        status: DoseStatus = .taken,
        scheduledAt: Date,
        recordedAt: Date? = nil,
        notes: String? = nil,
        medication: MedicationRecord? = nil
    ) {
        self.id = id
        self.statusRaw = status.rawValue
        self.scheduledAt = scheduledAt
        self.recordedAt = recordedAt
        self.notes = notes
        self.medication = medication
    }
}
