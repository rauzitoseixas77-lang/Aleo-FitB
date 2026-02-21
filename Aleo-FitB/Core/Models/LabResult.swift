import Foundation
import SwiftData

@Model
final class LabResult {
    @Attribute(.unique) var id: String
    var testName: String
    var value: Double
    var unit: String
    var normalRangeLow: Double?
    var normalRangeHigh: Double?
    var statusRaw: String
    var categoryRaw: String
    var sourceRaw: String
    var sourceDocumentId: String?
    var ocrConfidence: Double?
    var collectedAt: Date
    var importedAt: Date
    var isReviewed: Bool

    // MARK: - Computed Enum Accessors

    var status: LabStatus {
        get { LabStatus(rawValue: statusRaw) ?? .normal }
        set { statusRaw = newValue.rawValue }
    }

    var category: LabCategory {
        get { LabCategory(rawValue: categoryRaw) ?? .other }
        set { categoryRaw = newValue.rawValue }
    }

    var source: DataSource {
        get { DataSource(rawValue: sourceRaw) ?? .manual }
        set { sourceRaw = newValue.rawValue }
    }

    // MARK: - Computed Helpers

    var isOutOfRange: Bool {
        status == .low || status == .high || status == .critical
    }

    var normalRangeDescription: String? {
        guard let low = normalRangeLow, let high = normalRangeHigh else { return nil }
        return "\(String(format: "%.1f", low)) - \(String(format: "%.1f", high)) \(unit)"
    }

    // MARK: - Init

    init(
        id: String = UUID().uuidString,
        testName: String,
        value: Double,
        unit: String,
        normalRangeLow: Double? = nil,
        normalRangeHigh: Double? = nil,
        status: LabStatus = .normal,
        category: LabCategory = .other,
        source: DataSource = .manual,
        sourceDocumentId: String? = nil,
        ocrConfidence: Double? = nil,
        collectedAt: Date = Date(),
        importedAt: Date = Date(),
        isReviewed: Bool = false
    ) {
        self.id = id
        self.testName = testName
        self.value = value
        self.unit = unit
        self.normalRangeLow = normalRangeLow
        self.normalRangeHigh = normalRangeHigh
        self.statusRaw = status.rawValue
        self.categoryRaw = category.rawValue
        self.sourceRaw = source.rawValue
        self.sourceDocumentId = sourceDocumentId
        self.ocrConfidence = ocrConfidence
        self.collectedAt = collectedAt
        self.importedAt = importedAt
        self.isReviewed = isReviewed
    }
}
