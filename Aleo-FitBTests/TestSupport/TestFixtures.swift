import Foundation
@testable import Aleo_FitB

/// Factory methods for creating test objects with sensible defaults.
/// All methods are static and produce detached model objects (not yet inserted into a context).
enum TestFixtures {

    // MARK: - Lab Results

    static func makeLabResult(
        id: String = UUID().uuidString,
        testName: String = "Hemoglobin A1c",
        value: Double = 5.4,
        unit: String = "%",
        normalRangeLow: Double? = 4.0,
        normalRangeHigh: Double? = 5.6,
        status: LabStatus = .normal,
        category: LabCategory = .metabolic,
        source: DataSource = .manual,
        ocrConfidence: Double? = nil,
        collectedAt: Date = Date(),
        isReviewed: Bool = true
    ) -> LabResult {
        LabResult(
            id: id,
            testName: testName,
            value: value,
            unit: unit,
            normalRangeLow: normalRangeLow,
            normalRangeHigh: normalRangeHigh,
            status: status,
            category: category,
            source: source,
            ocrConfidence: ocrConfidence,
            collectedAt: collectedAt,
            isReviewed: isReviewed
        )
    }

    /// Creates a set of common lab results covering multiple categories.
    static func makeLabResultSet() -> [LabResult] {
        [
            makeLabResult(testName: "Glucose", value: 95, unit: "mg/dL", normalRangeLow: 70, normalRangeHigh: 100, category: .metabolic),
            makeLabResult(testName: "Total Cholesterol", value: 210, unit: "mg/dL", normalRangeLow: 0, normalRangeHigh: 200, status: .high, category: .lipid),
            makeLabResult(testName: "Hemoglobin", value: 14.5, unit: "g/dL", normalRangeLow: 12.0, normalRangeHigh: 16.0, category: .cbc),
            makeLabResult(testName: "TSH", value: 2.1, unit: "mIU/L", normalRangeLow: 0.4, normalRangeHigh: 4.0, category: .thyroid),
            makeLabResult(testName: "Vitamin D", value: 22, unit: "ng/mL", normalRangeLow: 30, normalRangeHigh: 100, status: .low, category: .vitamin),
        ]
    }

    // MARK: - Genetic Variants

    static func makeGeneticVariant(
        id: String = UUID().uuidString,
        rsid: String = "rs4988235",
        chromosome: String = "2",
        position: Int = 136608646,
        genotype: String = "AG",
        gene: String? = "MCM6",
        traitCategory: String? = "Nutrition",
        clinicalSignificance: String? = "Lactose tolerance likely",
        sourceFile: String? = "23andme_raw.txt"
    ) -> GeneticVariant {
        GeneticVariant(
            id: id,
            rsid: rsid,
            chromosome: chromosome,
            position: position,
            genotype: genotype,
            gene: gene,
            traitCategory: traitCategory,
            clinicalSignificance: clinicalSignificance,
            sourceFile: sourceFile
        )
    }

    static func makeGeneticVariantSet() -> [GeneticVariant] {
        [
            makeGeneticVariant(rsid: "rs4988235", genotype: "AG", gene: "MCM6", clinicalSignificance: "Lactose tolerance likely"),
            makeGeneticVariant(rsid: "rs1801133", genotype: "CT", gene: "MTHFR", clinicalSignificance: "Reduced folate metabolism"),
            makeGeneticVariant(rsid: "rs12345", genotype: "AA", gene: nil, clinicalSignificance: nil), // Not significant
        ]
    }

    // MARK: - Biometric Readings

    static func makeBiometricReading(
        id: String = UUID().uuidString,
        type: BiometricType = .heartRate,
        value: Double = 72,
        secondaryValue: Double? = nil,
        source: DataSource = .healthKit,
        recordedAt: Date = Date()
    ) -> BiometricReading {
        BiometricReading(
            id: id,
            type: type,
            value: value,
            secondaryValue: secondaryValue,
            source: source,
            recordedAt: recordedAt
        )
    }

    static func makeBiometricReadingSet() -> [BiometricReading] {
        [
            makeBiometricReading(type: .heartRate, value: 68),
            makeBiometricReading(type: .hrv, value: 45),
            makeBiometricReading(type: .spo2, value: 98),
            makeBiometricReading(type: .bloodPressureSystolic, value: 120, secondaryValue: 80),
            makeBiometricReading(type: .respiratoryRate, value: 16),
        ]
    }

    // MARK: - Medications

    static func makeMedicationRecord(
        id: String = UUID().uuidString,
        name: String = "Metformin",
        dosage: String = "500mg",
        instructions: String? = "Take with food",
        frequency: MedicationFrequency = .daily,
        isActive: Bool = true,
        startedAt: Date = Calendar.current.date(byAdding: .month, value: -1, to: Date()) ?? Date()
    ) -> MedicationRecord {
        MedicationRecord(
            id: id,
            name: name,
            dosage: dosage,
            instructions: instructions,
            frequency: frequency,
            isActive: isActive,
            startedAt: startedAt
        )
    }

    static func makeMedicationDose(
        id: String = UUID().uuidString,
        status: DoseStatus = .taken,
        scheduledAt: Date = Date(),
        recordedAt: Date? = Date(),
        medication: MedicationRecord? = nil
    ) -> MedicationDose {
        MedicationDose(
            id: id,
            status: status,
            scheduledAt: scheduledAt,
            recordedAt: recordedAt,
            medication: medication
        )
    }

    // MARK: - Training (existing models)

    static func makeTrainingPlan(
        goal: TrainingGoal = .hypertrophy,
        split: TrainingSplit = .pushPullLegs,
        level: ExperienceLevel = .intermediate,
        duration: Int = 60
    ) -> TrainingPlan {
        TrainingPlan(
            goal: goal,
            split: split,
            experienceLevel: level,
            defaultDurationMinutes: duration
        )
    }

    static func makeUserPreferences() -> UserPreferences {
        UserPreferences()
    }

    static func makeEquipmentProfile(
        equipment: [ExerciseEquipment] = [.barbell, .dumbbell, .cable, .machine, .bodyweight]
    ) -> EquipmentProfile {
        EquipmentProfile(availableEquipment: equipment)
    }
}
