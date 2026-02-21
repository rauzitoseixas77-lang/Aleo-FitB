import Foundation

// MARK: - Lab & Health Status

enum LabStatus: String, Codable, CaseIterable {
    case normal
    case low
    case high
    case critical

    var displayName: String {
        switch self {
        case .normal: return "Normal"
        case .low: return "Low"
        case .high: return "High"
        case .critical: return "Critical"
        }
    }
}

enum LabCategory: String, Codable, CaseIterable {
    case metabolic
    case lipid
    case cbc
    case hormone
    case vitamin
    case thyroid
    case liver
    case kidney
    case other

    var displayName: String {
        switch self {
        case .metabolic: return "Metabolic"
        case .lipid: return "Lipid Panel"
        case .cbc: return "Blood Count"
        case .hormone: return "Hormones"
        case .vitamin: return "Vitamins & Minerals"
        case .thyroid: return "Thyroid"
        case .liver: return "Liver"
        case .kidney: return "Kidney"
        case .other: return "Other"
        }
    }

    var icon: String {
        switch self {
        case .metabolic: return "chart.bar.fill"
        case .lipid: return "drop.fill"
        case .cbc: return "cross.vial.fill"
        case .hormone: return "waveform.path.ecg"
        case .vitamin: return "leaf.fill"
        case .thyroid: return "bolt.heart.fill"
        case .liver: return "liver.fill"
        case .kidney: return "kidneys.fill"
        case .other: return "testtube.2"
        }
    }
}

// MARK: - Data Source

enum DataSource: String, Codable, CaseIterable {
    case manual
    case ocr
    case healthKit
    case fhir
    case genetic
    case oura

    var displayName: String {
        switch self {
        case .manual: return "Manual Entry"
        case .ocr: return "Scanned Document"
        case .healthKit: return "Apple Health"
        case .fhir: return "Medical Record"
        case .genetic: return "Genetic Data"
        case .oura: return "Oura Ring"
        }
    }
}

// MARK: - Biometrics

enum BiometricType: String, Codable, CaseIterable {
    case heartRate
    case hrv
    case spo2
    case bloodPressureSystolic
    case bloodPressureDiastolic
    case bodyTemperature
    case respiratoryRate

    var displayName: String {
        switch self {
        case .heartRate: return "Heart Rate"
        case .hrv: return "HRV"
        case .spo2: return "SpO2"
        case .bloodPressureSystolic: return "Blood Pressure (Sys)"
        case .bloodPressureDiastolic: return "Blood Pressure (Dia)"
        case .bodyTemperature: return "Body Temperature"
        case .respiratoryRate: return "Respiratory Rate"
        }
    }

    var unit: String {
        switch self {
        case .heartRate: return "bpm"
        case .hrv: return "ms"
        case .spo2: return "%"
        case .bloodPressureSystolic, .bloodPressureDiastolic: return "mmHg"
        case .bodyTemperature: return "°F"
        case .respiratoryRate: return "breaths/min"
        }
    }

    var icon: String {
        switch self {
        case .heartRate: return "heart.fill"
        case .hrv: return "waveform.path.ecg"
        case .spo2: return "lungs.fill"
        case .bloodPressureSystolic, .bloodPressureDiastolic: return "gauge.with.dots.needle.33percent"
        case .bodyTemperature: return "thermometer.medium"
        case .respiratoryRate: return "wind"
        }
    }
}

// MARK: - Medications

enum MedicationFrequency: String, Codable, CaseIterable {
    case daily
    case twiceDaily
    case threeTimesDaily
    case weekly
    case asNeeded

    var displayName: String {
        switch self {
        case .daily: return "Once Daily"
        case .twiceDaily: return "Twice Daily"
        case .threeTimesDaily: return "Three Times Daily"
        case .weekly: return "Weekly"
        case .asNeeded: return "As Needed"
        }
    }
}

enum DoseStatus: String, Codable, CaseIterable {
    case taken
    case skipped
    case delayed

    var displayName: String {
        switch self {
        case .taken: return "Taken"
        case .skipped: return "Skipped"
        case .delayed: return "Delayed"
        }
    }

    var icon: String {
        switch self {
        case .taken: return "checkmark.circle.fill"
        case .skipped: return "xmark.circle.fill"
        case .delayed: return "clock.fill"
        }
    }
}

// MARK: - Trend

enum TrendDirection: String, Codable {
    case up
    case down
    case stable

    var icon: String {
        switch self {
        case .up: return "arrow.up.right"
        case .down: return "arrow.down.right"
        case .stable: return "arrow.right"
        }
    }
}
