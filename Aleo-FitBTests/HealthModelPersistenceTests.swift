import Testing
import Foundation
import SwiftData
@testable import Aleo_FitB

@MainActor
@Suite("Health Model Persistence Tests")
struct HealthModelPersistenceTests {

    // MARK: - LabResult CRUD

    @Test("LabResult insert and fetch")
    func labResultInsertFetch() throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)

        let lab = TestFixtures.makeLabResult(testName: "Glucose", value: 95, unit: "mg/dL")
        context.insert(lab)
        try context.save()

        let descriptor = FetchDescriptor<LabResult>()
        let results = try context.fetch(descriptor)
        #expect(results.count == 1)
        #expect(results.first?.testName == "Glucose")
        #expect(results.first?.value == 95)
    }

    @Test("LabResult status enum round-trips through raw string")
    func labResultStatusRoundTrip() throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)

        let lab = TestFixtures.makeLabResult(status: .high)
        context.insert(lab)
        try context.save()

        let results = try context.fetch(FetchDescriptor<LabResult>())
        #expect(results.first?.status == .high)
        #expect(results.first?.statusRaw == "high")
    }

    @Test("LabResult isOutOfRange computed property")
    func labResultOutOfRange() {
        let normalLab = TestFixtures.makeLabResult(status: .normal)
        let highLab = TestFixtures.makeLabResult(status: .high)
        let lowLab = TestFixtures.makeLabResult(status: .low)
        let criticalLab = TestFixtures.makeLabResult(status: .critical)

        #expect(!normalLab.isOutOfRange)
        #expect(highLab.isOutOfRange)
        #expect(lowLab.isOutOfRange)
        #expect(criticalLab.isOutOfRange)
    }

    @Test("LabResult normalRangeDescription formats correctly")
    func labResultRangeDescription() {
        let labWithRange = TestFixtures.makeLabResult(
            unit: "mg/dL", normalRangeLow: 70, normalRangeHigh: 100
        )
        let labWithoutRange = TestFixtures.makeLabResult(
            normalRangeLow: nil, normalRangeHigh: nil
        )

        #expect(labWithRange.normalRangeDescription?.contains("70.0") == true)
        #expect(labWithRange.normalRangeDescription?.contains("100.0") == true)
        #expect(labWithoutRange.normalRangeDescription == nil)
    }

    @Test("LabResult category enum round-trips")
    func labResultCategoryRoundTrip() throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)

        for category in LabCategory.allCases {
            let lab = TestFixtures.makeLabResult(category: category)
            context.insert(lab)
        }
        try context.save()

        let results = try context.fetch(FetchDescriptor<LabResult>())
        let categories = Set(results.map(\.category))
        #expect(categories.count == LabCategory.allCases.count)
    }

    @Test("Multiple lab results with unique IDs")
    func multipleLabResults() throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)

        let labs = TestFixtures.makeLabResultSet()
        labs.forEach { context.insert($0) }
        try context.save()

        let results = try context.fetch(FetchDescriptor<LabResult>())
        #expect(results.count == 5)
    }

    // MARK: - GeneticVariant CRUD

    @Test("GeneticVariant insert and fetch")
    func geneticVariantInsertFetch() throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)

        let variant = TestFixtures.makeGeneticVariant()
        context.insert(variant)
        try context.save()

        let results = try context.fetch(FetchDescriptor<GeneticVariant>())
        #expect(results.count == 1)
        #expect(results.first?.rsid == "rs4988235")
        #expect(results.first?.genotype == "AG")
    }

    @Test("GeneticVariant isSignificant computed property")
    func geneticVariantSignificance() {
        let significant = TestFixtures.makeGeneticVariant(clinicalSignificance: "Lactose tolerance")
        let notSignificant = TestFixtures.makeGeneticVariant(clinicalSignificance: nil)
        let emptySignificance = TestFixtures.makeGeneticVariant(clinicalSignificance: "")

        #expect(significant.isSignificant)
        #expect(!notSignificant.isSignificant)
        #expect(!emptySignificance.isSignificant)
    }

    @Test("Batch insert genetic variants")
    func batchInsertGeneticVariants() throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)

        let variants = TestFixtures.makeGeneticVariantSet()
        variants.forEach { context.insert($0) }
        try context.save()

        let results = try context.fetch(FetchDescriptor<GeneticVariant>())
        #expect(results.count == 3)
    }

    // MARK: - BiometricReading CRUD

    @Test("BiometricReading insert and fetch")
    func biometricReadingInsertFetch() throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)

        let reading = TestFixtures.makeBiometricReading(type: .heartRate, value: 72)
        context.insert(reading)
        try context.save()

        let results = try context.fetch(FetchDescriptor<BiometricReading>())
        #expect(results.count == 1)
        #expect(results.first?.type == .heartRate)
        #expect(results.first?.value == 72)
    }

    @Test("BiometricReading formattedValue for heart rate")
    func biometricFormattedValueHeartRate() {
        let reading = TestFixtures.makeBiometricReading(type: .heartRate, value: 72)
        #expect(reading.formattedValue == "72 bpm")
    }

    @Test("BiometricReading formattedValue for blood pressure")
    func biometricFormattedValueBloodPressure() {
        let reading = TestFixtures.makeBiometricReading(
            type: .bloodPressureSystolic, value: 120, secondaryValue: 80
        )
        #expect(reading.formattedValue == "120/80 mmHg")
    }

    @Test("BiometricReading formattedValue for SpO2")
    func biometricFormattedValueSpO2() {
        let reading = TestFixtures.makeBiometricReading(type: .spo2, value: 98)
        #expect(reading.formattedValue == "98%")
    }

    @Test("BiometricReading type enum round-trips")
    func biometricTypeRoundTrip() throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)

        for type in BiometricType.allCases {
            let reading = TestFixtures.makeBiometricReading(type: type, value: 50)
            context.insert(reading)
        }
        try context.save()

        let results = try context.fetch(FetchDescriptor<BiometricReading>())
        let types = Set(results.map(\.type))
        #expect(types.count == BiometricType.allCases.count)
    }

    // MARK: - MedicationRecord CRUD

    @Test("MedicationRecord insert and fetch")
    func medicationRecordInsertFetch() throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)

        let med = TestFixtures.makeMedicationRecord(name: "Aspirin", dosage: "81mg")
        context.insert(med)
        try context.save()

        let results = try context.fetch(FetchDescriptor<MedicationRecord>())
        #expect(results.count == 1)
        #expect(results.first?.name == "Aspirin")
        #expect(results.first?.dosage == "81mg")
        #expect(results.first?.isActive == true)
    }

    @Test("MedicationRecord shortDescription")
    func medicationShortDescription() {
        let med = TestFixtures.makeMedicationRecord(name: "Metformin", dosage: "500mg")
        #expect(med.shortDescription == "Metformin 500mg")
    }

    @Test("MedicationRecord frequency enum round-trips")
    func medicationFrequencyRoundTrip() throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)

        let med = TestFixtures.makeMedicationRecord(frequency: .twiceDaily)
        context.insert(med)
        try context.save()

        let results = try context.fetch(FetchDescriptor<MedicationRecord>())
        #expect(results.first?.frequency == .twiceDaily)
    }

    @Test("MedicationRecord deactivation sets endedAt")
    func medicationDeactivation() throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)

        let med = TestFixtures.makeMedicationRecord()
        context.insert(med)
        try context.save()

        #expect(med.isActive == true)
        #expect(med.endedAt == nil)

        med.isActive = false
        med.endedAt = Date()
        try context.save()

        let results = try context.fetch(FetchDescriptor<MedicationRecord>())
        #expect(results.first?.isActive == false)
        #expect(results.first?.endedAt != nil)
    }

    // MARK: - MedicationDose CRUD

    @Test("MedicationDose insert and fetch")
    func medicationDoseInsertFetch() throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)

        let dose = TestFixtures.makeMedicationDose(status: .taken, scheduledAt: Date())
        context.insert(dose)
        try context.save()

        let results = try context.fetch(FetchDescriptor<MedicationDose>())
        #expect(results.count == 1)
        #expect(results.first?.statusEnum == .taken)
    }

    @Test("MedicationDose status enum round-trips")
    func doseStatusRoundTrip() throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)

        for status in DoseStatus.allCases {
            let dose = TestFixtures.makeMedicationDose(status: status, scheduledAt: Date())
            context.insert(dose)
        }
        try context.save()

        let results = try context.fetch(FetchDescriptor<MedicationDose>())
        let statuses = Set(results.map(\.statusEnum))
        #expect(statuses.count == DoseStatus.allCases.count)
    }

    @Test("MedicationDose isRecorded and isOverdue")
    func doseComputedProperties() {
        let recorded = TestFixtures.makeMedicationDose(
            scheduledAt: Date(), recordedAt: Date()
        )
        let overdue = TestFixtures.makeMedicationDose(
            scheduledAt: Date(timeIntervalSinceNow: -3600), recordedAt: nil
        )
        let future = TestFixtures.makeMedicationDose(
            scheduledAt: Date(timeIntervalSinceNow: 3600), recordedAt: nil
        )

        #expect(recorded.isRecorded)
        #expect(!recorded.isOverdue)
        #expect(!overdue.isRecorded)
        #expect(overdue.isOverdue)
        #expect(!future.isRecorded)
        #expect(!future.isOverdue)
    }

    // MARK: - Cascade Delete

    @Test("Deleting MedicationRecord cascades to doses")
    func cascadeDeleteMedicationToDoses() throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)

        let med = TestFixtures.makeMedicationRecord()
        context.insert(med)

        let dose1 = TestFixtures.makeMedicationDose(scheduledAt: Date(), medication: med)
        let dose2 = TestFixtures.makeMedicationDose(scheduledAt: Date(), medication: med)
        context.insert(dose1)
        context.insert(dose2)
        try context.save()

        // Verify setup
        let dosesBeforeDelete = try context.fetch(FetchDescriptor<MedicationDose>())
        #expect(dosesBeforeDelete.count == 2)

        // Delete medication
        context.delete(med)
        try context.save()

        // Verify cascade
        let medsAfter = try context.fetch(FetchDescriptor<MedicationRecord>())
        let dosesAfter = try context.fetch(FetchDescriptor<MedicationDose>())
        #expect(medsAfter.isEmpty)
        #expect(dosesAfter.isEmpty)
    }

    // MARK: - Adherence Calculation

    @Test("Adherence rate calculation with doses")
    func adherenceRateCalculation() throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)

        let med = TestFixtures.makeMedicationRecord()
        context.insert(med)

        // Add 4 doses: 3 taken, 1 skipped (within 7 days)
        let today = Date()
        for i in 0..<3 {
            let dose = MedicationDose(
                status: .taken,
                scheduledAt: Calendar.current.date(byAdding: .day, value: -i, to: today)!,
                recordedAt: today,
                medication: med
            )
            context.insert(dose)
        }
        let skippedDose = MedicationDose(
            status: .skipped,
            scheduledAt: Calendar.current.date(byAdding: .day, value: -4, to: today)!,
            recordedAt: today,
            medication: med
        )
        context.insert(skippedDose)
        try context.save()

        let adherence = med.adherenceRate(days: 7)
        #expect(adherence == 0.75) // 3 out of 4
    }

    @Test("Adherence rate returns 0 when no doses")
    func adherenceRateNoDoses() {
        let med = TestFixtures.makeMedicationRecord()
        #expect(med.adherenceRate(days: 7) == 0)
    }
}
