import Foundation
import SwiftData

@Model
final class BiometricReading {
    @Attribute(.unique) var id: String
    var typeRaw: String
    var value: Double
    var secondaryValue: Double?
    var unit: String
    var sourceRaw: String
    var recordedAt: Date
    var importedAt: Date

    // MARK: - Computed Enum Accessors

    var type: BiometricType {
        get { BiometricType(rawValue: typeRaw) ?? .heartRate }
        set { typeRaw = newValue.rawValue }
    }

    var source: DataSource {
        get { DataSource(rawValue: sourceRaw) ?? .healthKit }
        set { sourceRaw = newValue.rawValue }
    }

    // MARK: - Computed Helpers

    /// Formatted display value (e.g., "72 bpm", "120/80 mmHg").
    var formattedValue: String {
        if type == .bloodPressureSystolic, let diastolic = secondaryValue {
            return "\(Int(value))/\(Int(diastolic)) \(unit)"
        }
        if type == .spo2 {
            return "\(Int(value))\(unit)"
        }
        return "\(Int(value)) \(unit)"
    }

    // MARK: - Init

    init(
        id: String = UUID().uuidString,
        type: BiometricType,
        value: Double,
        secondaryValue: Double? = nil,
        unit: String? = nil,
        source: DataSource = .healthKit,
        recordedAt: Date = Date(),
        importedAt: Date = Date()
    ) {
        self.id = id
        self.typeRaw = type.rawValue
        self.value = value
        self.secondaryValue = secondaryValue
        self.unit = unit ?? type.unit
        self.sourceRaw = source.rawValue
        self.recordedAt = recordedAt
        self.importedAt = importedAt
    }
}
