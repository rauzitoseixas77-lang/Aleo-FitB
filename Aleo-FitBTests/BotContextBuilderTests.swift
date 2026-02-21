import Testing
import Foundation
@testable import Aleo_FitB

@MainActor
@Suite("BotContextBuilder Tests")
struct BotContextBuilderTests {

    private func makeBuilder(store: MockHealthDataStore? = nil) -> (BotContextBuilder, MockHealthDataStore) {
        let resolvedStore = store ?? MockHealthDataStore()
        let builder = BotContextBuilder(healthDataStore: resolvedStore)
        return (builder, resolvedStore)
    }

    // MARK: - Full Context

    @Test("Builds context with all data present")
    func fullContext() async {
        let store = MockHealthDataStore()
        store.labs = TestFixtures.makeLabResultSet()
        store.biometrics = TestFixtures.makeBiometricReadingSet()
        store.medications = [TestFixtures.makeMedicationRecord()]
        store.geneticVariants = TestFixtures.makeGeneticVariantSet()
        store.dashboardSnapshot = HealthDashboardSnapshot(
            latestLabs: [],
            labAlerts: [],
            biometricSummary: [],
            medicationAdherence: 0.85,
            activeMedicationCount: 1,
            sleepScore: nil,
            workoutSummary: .init(thisWeekCount: 3, weeklyGoal: 4, totalThisMonth: 12),
            bodyComposition: .init(weight: nil, weightUnit: "lb", bmi: nil, bodyFat: nil),
            geneticVariantCount: 3,
            lastUpdated: Date()
        )

        let (builder, _) = makeBuilder(store: store)
        let context = await builder.buildContext()

        #expect(context.contains("[Labs"))
        #expect(context.contains("[Biometrics"))
        #expect(context.contains("[Medications"))
        #expect(context.contains("[Workouts"))
        #expect(context.contains("[Genetics"))
    }

    @Test("Context includes lab values and statuses")
    func contextIncludesLabDetails() async {
        let store = MockHealthDataStore()
        store.labs = [
            TestFixtures.makeLabResult(testName: "Glucose", value: 95, status: .normal, source: .manual),
            TestFixtures.makeLabResult(testName: "Cholesterol", value: 210, status: .high, source: .ocr),
        ]

        let (builder, _) = makeBuilder(store: store)
        let context = await builder.buildContext()

        #expect(context.contains("Glucose"))
        #expect(context.contains("95.0"))
        #expect(context.contains("Cholesterol"))
        #expect(context.contains("High"))
        #expect(context.contains("Manual Entry"))
    }

    @Test("Context includes biometric readings with source")
    func contextIncludesBiometrics() async {
        let store = MockHealthDataStore()
        store.biometrics = [
            TestFixtures.makeBiometricReading(type: .heartRate, value: 68, source: .healthKit),
        ]

        let (builder, _) = makeBuilder(store: store)
        let context = await builder.buildContext()

        #expect(context.contains("Heart Rate"))
        #expect(context.contains("68 bpm"))
        #expect(context.contains("Apple Health"))
    }

    @Test("Context includes medication names and adherence")
    func contextIncludesMedications() async {
        let store = MockHealthDataStore()
        store.medications = [
            TestFixtures.makeMedicationRecord(name: "Metformin", dosage: "500mg", frequency: .daily)
        ]

        let (builder, _) = makeBuilder(store: store)
        let context = await builder.buildContext()

        #expect(context.contains("Metformin"))
        #expect(context.contains("500mg"))
        #expect(context.contains("Once Daily"))
    }

    @Test("Context includes workout summary")
    func contextIncludesWorkouts() async {
        let store = MockHealthDataStore()
        store.dashboardSnapshot = HealthDashboardSnapshot(
            latestLabs: [],
            labAlerts: [],
            biometricSummary: [],
            medicationAdherence: nil,
            activeMedicationCount: 0,
            sleepScore: nil,
            workoutSummary: .init(thisWeekCount: 3, weeklyGoal: 5, totalThisMonth: 10),
            bodyComposition: .init(weight: nil, weightUnit: "lb", bmi: nil, bodyFat: nil),
            geneticVariantCount: 0,
            lastUpdated: Date()
        )

        let (builder, _) = makeBuilder(store: store)
        let context = await builder.buildContext()

        #expect(context.contains("3/5"))
        #expect(context.contains("10 total"))
    }

    @Test("Context includes significant genetic variants")
    func contextIncludesGenetics() async {
        let store = MockHealthDataStore()
        store.geneticVariants = [
            TestFixtures.makeGeneticVariant(rsid: "rs4988235", genotype: "AG", gene: "MCM6", clinicalSignificance: "Lactose tolerance"),
        ]

        let (builder, _) = makeBuilder(store: store)
        let context = await builder.buildContext()

        #expect(context.contains("rs4988235"))
        #expect(context.contains("MCM6"))
        #expect(context.contains("AG"))
        #expect(context.contains("Lactose tolerance"))
    }

    // MARK: - Empty Data Handling

    @Test("Context handles no data gracefully")
    func emptyDataContext() async {
        let store = MockHealthDataStore()
        let (builder, _) = makeBuilder(store: store)
        let context = await builder.buildContext()

        #expect(context.contains("No lab data available"))
        #expect(context.contains("No biometric data available"))
        #expect(context.contains("No active medications"))
        #expect(context.contains("No genetic data imported"))
    }

    // MARK: - Truncation

    @Test("Context truncates when exceeding max length")
    func contextTruncation() async {
        let store = MockHealthDataStore()
        // BotContextBuilder calls fetchLatestLabs(limit: 10), so we need each entry to be very long
        // Also fill all sections with long data to exceed 12K chars total
        let longName = String(repeating: "A", count: 500)
        store.labs = (0..<10).map { i in
            TestFixtures.makeLabResult(
                testName: "\(longName)_\(i)",
                value: Double(i),
                unit: String(repeating: "U", count: 200)
            )
        }
        store.biometrics = (0..<10).map { _ in
            TestFixtures.makeBiometricReading(type: .heartRate, value: 72)
        }
        store.medications = (0..<20).map { i in
            TestFixtures.makeMedicationRecord(name: "\(longName)_med_\(i)", dosage: String(repeating: "D", count: 200))
        }
        store.geneticVariants = (0..<20).map { i in
            TestFixtures.makeGeneticVariant(
                rsid: "rs\(i)",
                gene: String(repeating: "G", count: 200),
                clinicalSignificance: String(repeating: "S", count: 300)
            )
        }

        let (builder, _) = makeBuilder(store: store)
        let context = await builder.buildContext()

        #expect(context.contains("[Context truncated due to length]"))
        // Verify it's actually capped (12000 + truncation message)
        #expect(context.count <= 12_100)
    }

    // MARK: - Provenance Tagging

    @Test("Lab entries include source provenance tag")
    func labProvenanceTag() async {
        let store = MockHealthDataStore()
        store.labs = [
            TestFixtures.makeLabResult(source: .ocr),
        ]

        let (builder, _) = makeBuilder(store: store)
        let context = await builder.buildContext()

        #expect(context.contains("[source: Scanned Document]"))
    }

    @Test("Biometric entries include source provenance tag")
    func biometricProvenanceTag() async {
        let store = MockHealthDataStore()
        store.biometrics = [
            TestFixtures.makeBiometricReading(source: .oura),
        ]

        let (builder, _) = makeBuilder(store: store)
        let context = await builder.buildContext()

        #expect(context.contains("[source: Oura Ring]"))
    }
}
