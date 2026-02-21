import Testing
@testable import Aleo_FitB

@Suite("LabParsingService Tests")
struct LabParsingServiceTests {

    let parser = LabParsingService()

    // MARK: - Standard Format (Pattern 1)

    @Test("Standard: Glucose with range and Normal flag")
    func testStandardGlucoseWithRange() {
        let result = parser.tryParseLabLine("Glucose  95  mg/dL  70-100  Normal", confidence: 0.95)

        #expect(result != nil)
        #expect(result?.testName == "Glucose")
        #expect(result?.value == 95)
        #expect(result?.unit == "mg/dL")
        #expect(result?.normalRangeLow == 70.0)
        #expect(result?.normalRangeHigh == 100.0)
        #expect(result?.status == .normal)
        #expect(result?.category == .metabolic)
    }

    @Test("Standard: Hemoglobin A1c with less-than range")
    func testStandardHbA1c() {
        let result = parser.tryParseLabLine("Hemoglobin A1c  5.6  %  <5.7", confidence: 0.92)

        #expect(result != nil)
        #expect(result?.testName == "Hemoglobin A1c")
        #expect(result?.value == 5.6)
        #expect(result?.unit == "%")
        #expect(result?.normalRangeHigh == Optional(5.7))
        #expect(result?.status == .normal)
    }

    @Test("Standard: Total Cholesterol with H flag")
    func testStandardCholesterolHigh() {
        let result = parser.tryParseLabLine("Total Cholesterol  210  mg/dL  H  <200", confidence: 0.90)

        #expect(result != nil)
        #expect(result?.testName == "Total Cholesterol")
        #expect(result?.value == 210)
        #expect(result?.unit == "mg/dL")
        #expect(result?.status == .high)
        #expect(result?.category == .lipid)
    }

    @Test("Standard: TSH with range")
    func testStandardTSH() {
        let result = parser.tryParseLabLine("TSH  2.5  mIU/L  0.4-4.0", confidence: 0.88)

        #expect(result != nil)
        #expect(result?.testName == "TSH")
        #expect(result?.value == 2.5)
        #expect(result?.unit == "mIU/L")
        #expect(result?.normalRangeLow == Optional(0.4))
        #expect(result?.normalRangeHigh == Optional(4.0))
        #expect(result?.status == .normal)
        #expect(result?.category == .thyroid)
    }

    @Test("Standard: HDL Cholesterol")
    func testStandardHDL() {
        let result = parser.tryParseLabLine("HDL Cholesterol  55  mg/dL  >40", confidence: 0.93)

        #expect(result != nil)
        #expect(result?.testName == "HDL Cholesterol")
        #expect(result?.value == 55)
        #expect(result?.unit == "mg/dL")
        #expect(result?.category == .lipid)
    }

    @Test("Standard: WBC with K/uL unit")
    func testStandardWBC() {
        let result = parser.tryParseLabLine("WBC  7.2  K/uL  4.5-11.0", confidence: 0.91)

        #expect(result != nil)
        #expect(result?.testName == "WBC")
        #expect(result?.value == 7.2)
        #expect(result?.unit == "K/uL")
        #expect(result?.status == .normal)
        #expect(result?.category == .cbc)
    }

    @Test("Standard: Vitamin D")
    func testStandardVitaminD() {
        let result = parser.tryParseLabLine("Vitamin D  32  ng/mL  30-100", confidence: 0.87)

        #expect(result != nil)
        #expect(result?.testName == "Vitamin D")
        #expect(result?.value == 32)
        #expect(result?.unit == "ng/mL")
        #expect(result?.status == .normal)
        #expect(result?.category == .vitamin)
    }

    @Test("Standard: ALT liver enzyme")
    func testStandardALT() {
        let result = parser.tryParseLabLine("ALT  28  U/L  7-56", confidence: 0.94)

        #expect(result != nil)
        #expect(result?.testName == "ALT")
        #expect(result?.value == 28)
        #expect(result?.unit == "U/L")
        #expect(result?.status == .normal)
        #expect(result?.category == .liver)
    }

    // MARK: - Status-as-Name Bug (the main bug being fixed)

    @Test("Bug: 'Normal >' should NOT be the test name")
    func testStatusAsNameNormal() {
        let result = parser.tryParseLabLine("Normal > 39.0 mg/dL", confidence: 0.85)

        #expect(result != nil)
        #expect(result?.testName != "Normal >")
        #expect(result?.testName == "Unknown Test")
        #expect(result?.value == 39.0)
        #expect(result?.status == .normal)
        #expect((result?.confidence ?? 1.0) <= 0.3) // Lowered confidence
    }

    @Test("Bug: 'High >=' should NOT be the test name")
    func testStatusAsNameHigh() {
        let result = parser.tryParseLabLine("High >= 210 mg/dL", confidence: 0.90)

        #expect(result != nil)
        #expect(result?.testName != "High >=")
        #expect(result?.testName == "Unknown Test")
        #expect(result?.status == .high)
        #expect((result?.confidence ?? 1.0) <= 0.3)
    }

    @Test("Bug: 'Critical >' should NOT be the test name")
    func testStatusAsNameCritical() {
        let result = parser.tryParseLabLine("Critical > 450 mg/dL", confidence: 0.88)

        #expect(result != nil)
        #expect(result?.testName != "Critical >")
        #expect(result?.testName == "Unknown Test")
        #expect(result?.status == .critical)
        #expect((result?.confidence ?? 1.0) <= 0.3)
    }

    @Test("Bug: 'Low' should NOT be the test name")
    func testStatusAsNameLow() {
        let result = parser.tryParseLabLine("Low 2.1 ng/mL", confidence: 0.80)

        #expect(result != nil)
        #expect(result?.testName != "Low")
        #expect(result?.testName == "Unknown Test")
        #expect(result?.status == .low)
    }

    // MARK: - Reversed Format with Trailing Name (Pattern 2)

    @Test("Reversed: 'Normal > 39.0 mg/dL Glucose' extracts Glucose")
    func testReversedWithTrailingName() {
        let result = parser.tryParseLabLine("Normal > 39.0 mg/dL Glucose", confidence: 0.85)

        #expect(result != nil)
        #expect(result?.testName == "Glucose")
        #expect(result?.value == 39.0)
        #expect(result?.unit == "mg/dL")
        #expect(result?.status == .normal)
        #expect(result?.confidence == 0.85) // Not lowered since name was found
    }

    // MARK: - Edge Cases

    @Test("Empty string returns nil")
    func testEmptyString() {
        let result = parser.tryParseLabLine("", confidence: 0.95)
        #expect(result == nil)
    }

    @Test("No numeric value returns nil")
    func testNoNumber() {
        let result = parser.tryParseLabLine("Glucose Normal mg/dL", confidence: 0.90)
        #expect(result == nil)
    }

    @Test("No unit returns nil")
    func testNoUnit() {
        let result = parser.tryParseLabLine("Glucose 95", confidence: 0.90)
        #expect(result == nil)
    }

    @Test("Random text returns nil")
    func testRandomText() {
        let result = parser.tryParseLabLine("Patient: John Smith DOB: 01/15/1990", confidence: 0.80)
        #expect(result == nil)
    }

    @Test("Single letter H flag is detected as high")
    func testSingleLetterHFlag() {
        let result = parser.tryParseLabLine("H 250 mg/dL", confidence: 0.75)

        #expect(result != nil)
        #expect(result?.testName == "Unknown Test")
        #expect(result?.status == .high)
    }
}
