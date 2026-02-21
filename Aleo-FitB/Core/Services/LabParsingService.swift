import Foundation
import Vision
import UIKit
import os

private let logger = Logger(subsystem: "com.aleo.healthcoach", category: "LabParsing")

/// Errors specific to lab result parsing.
enum LabParsingError: LocalizedError {
    case imageNotReadable
    case ocrFailed(String)
    case noResultsFound
    case pdfNotReadable

    var errorDescription: String? {
        switch self {
        case .imageNotReadable:
            return "Unable to read the image."
        case .ocrFailed(let detail):
            return "OCR processing failed: \(detail)"
        case .noResultsFound:
            return "No lab results could be extracted from this image."
        case .pdfNotReadable:
            return "Unable to read the PDF document."
        }
    }
}

/// A single extracted lab value before user review/confirmation.
struct ExtractedLabValue: Identifiable {
    let id = UUID().uuidString
    var testName: String
    var value: Double
    var unit: String
    var normalRangeLow: Double?
    var normalRangeHigh: Double?
    var status: LabStatus
    var category: LabCategory
    var confidence: Double // 0.0-1.0 OCR confidence

    /// Confidence level for UI display.
    var confidenceLevel: ConfidenceLevel {
        if confidence >= 0.9 { return .high }
        if confidence >= 0.7 { return .medium }
        return .low
    }

    enum ConfidenceLevel {
        case high, medium, low

        var displayName: String {
            switch self {
            case .high: return "High"
            case .medium: return "Medium"
            case .low: return "Low"
            }
        }
    }
}

/// Service for extracting lab results from images and PDFs using Apple Vision OCR.
struct LabParsingService {

    // MARK: - Public API

    /// Extract lab results from a UIImage (camera capture or photo library).
    func extractFromImage(_ image: UIImage) async throws -> [ExtractedLabValue] {
        guard let cgImage = image.cgImage else {
            throw LabParsingError.imageNotReadable
        }

        let recognizedText = try await performOCR(on: cgImage)
        let results = parseLabValues(from: recognizedText)

        if results.isEmpty {
            throw LabParsingError.noResultsFound
        }

        logger.info("Extracted \(results.count) lab values from image")
        return results
    }

    /// Extract lab results from a PDF at the given URL.
    func extractFromPDF(at url: URL) async throws -> [ExtractedLabValue] {
        let images = try renderPDFToImages(url: url)

        var allResults: [ExtractedLabValue] = []
        for image in images {
            let recognizedText = try await performOCR(on: image)
            let results = parseLabValues(from: recognizedText)
            allResults.append(contentsOf: results)
        }

        if allResults.isEmpty {
            throw LabParsingError.noResultsFound
        }

        // Deduplicate by test name (keep highest confidence)
        let deduplicated = Dictionary(grouping: allResults, by: { $0.testName })
            .compactMap { _, values in values.max(by: { $0.confidence < $1.confidence }) }

        logger.info("Extracted \(deduplicated.count) lab values from PDF (\(images.count) pages)")
        return deduplicated
    }

    /// Convert extracted values to LabResult models for persistence.
    func convertToLabResults(
        _ extractedValues: [ExtractedLabValue],
        collectedAt: Date = Date()
    ) -> [LabResult] {
        extractedValues.map { extracted in
            LabResult(
                testName: extracted.testName,
                value: extracted.value,
                unit: extracted.unit,
                normalRangeLow: extracted.normalRangeLow,
                normalRangeHigh: extracted.normalRangeHigh,
                status: extracted.status,
                category: extracted.category,
                source: .ocr,
                ocrConfidence: extracted.confidence,
                collectedAt: collectedAt,
                importedAt: Date(),
                isReviewed: false
            )
        }
    }

    // MARK: - OCR

    /// Perform OCR using Apple Vision framework.
    private func performOCR(on cgImage: CGImage) async throws -> [(text: String, confidence: Float)] {
        try await withCheckedThrowingContinuation { continuation in
            let request = VNRecognizeTextRequest { request, error in
                if let error {
                    continuation.resume(throwing: LabParsingError.ocrFailed(error.localizedDescription))
                    return
                }

                guard let observations = request.results as? [VNRecognizedTextObservation] else {
                    continuation.resume(returning: [])
                    return
                }

                let results = observations.compactMap { observation -> (text: String, confidence: Float)? in
                    guard let candidate = observation.topCandidates(1).first else { return nil }
                    return (text: candidate.string, confidence: candidate.confidence)
                }

                continuation.resume(returning: results)
            }

            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true

            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: LabParsingError.ocrFailed(error.localizedDescription))
            }
        }
    }

    // MARK: - PDF Rendering

    /// Render PDF pages to CGImages for OCR processing.
    private func renderPDFToImages(url: URL, maxPages: Int = 10) throws -> [CGImage] {
        guard let document = CGPDFDocument(url as CFURL) else {
            throw LabParsingError.pdfNotReadable
        }

        let pageCount = min(document.numberOfPages, maxPages)
        var images: [CGImage] = []

        for pageIndex in 1...pageCount {
            guard let page = document.page(at: pageIndex) else { continue }

            let pageRect = page.getBoxRect(.mediaBox)
            let scale: CGFloat = 2.0 // 2x for better OCR accuracy
            let width = Int(pageRect.width * scale)
            let height = Int(pageRect.height * scale)

            let colorSpace = CGColorSpaceCreateDeviceRGB()
            guard let context = CGContext(
                data: nil,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: width * 4,
                space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { continue }

            context.setFillColor(UIColor.white.cgColor)
            context.fill(CGRect(x: 0, y: 0, width: width, height: height))

            context.scaleBy(x: scale, y: scale)
            context.drawPDFPage(page)

            if let image = context.makeImage() {
                images.append(image)
            }
        }

        return images
    }

    // MARK: - Text Parsing

    /// Parse recognized text lines into structured lab values.
    private func parseLabValues(from textLines: [(text: String, confidence: Float)]) -> [ExtractedLabValue] {
        var results: [ExtractedLabValue] = []

        for line in textLines {
            if let labValue = tryParseLabLine(line.text, confidence: Double(line.confidence)) {
                results.append(labValue)
            }
        }

        return results
    }

    /// Known status keywords that should NOT be treated as test names.
    private static let statusKeywords: Set<String> = [
        "normal", "high", "low", "critical", "abnormal",
        "h", "l", "hh", "ll", "a", "n", "crit"
    ]

    /// Unit pattern shared across all regex patterns.
    private static let unitGroup = #"(mg/dL|g/dL|%|mIU/L|μIU/mL|ng/mL|pg/mL|mEq/L|mmol/L|U/L|IU/L|cells/uL|K/uL|M/uL|fL|pg|mg/L|mcg/dL|nmol/L|pmol/L|μg/dL)"#

    /// Check if a captured string is a status flag rather than a real test name.
    private func isStatusKeyword(_ text: String) -> Bool {
        let cleaned = text
            .trimmingCharacters(in: .whitespaces)
            .replacingOccurrences(of: ">", with: "")
            .replacingOccurrences(of: "<", with: "")
            .replacingOccurrences(of: "=", with: "")
            .replacingOccurrences(of: "*", with: "")
            .trimmingCharacters(in: .whitespaces)
            .lowercased()
        return Self.statusKeywords.contains(cleaned)
    }

    /// Extract a status hint from text that looks like a flag (e.g. "Normal >", "High >=").
    private func statusFromFlagText(_ text: String) -> LabStatus? {
        let upper = text.uppercased()
        if upper.contains("CRITICAL") || upper.contains("CRIT") { return .critical }
        if upper.contains("HIGH") || upper.hasPrefix("H") && text.count <= 4 { return .high }
        if upper.contains("LOW") || upper.hasPrefix("L") && text.count <= 4 { return .low }
        if upper.contains("NORMAL") || upper.hasPrefix("N") && text.count <= 4 { return .normal }
        return nil
    }

    /// Attempt to parse a single OCR text line as a lab result.
    /// Common formats:
    /// - "Glucose  95  mg/dL  70-100  Normal"          (Pattern 1: standard)
    /// - "Hemoglobin A1c  5.6 %  <5.7"                 (Pattern 1: standard)
    /// - "Total Cholesterol  210  mg/dL  H  <200"      (Pattern 1: flag after unit)
    /// - "Normal > 39.0 mg/dL"                          (Pattern 2: reversed — flag before value)
    /// - "Normal > 39.0 mg/dL Glucose"                  (Pattern 2: reversed with trailing name)
    func tryParseLabLine(_ text: String, confidence: Double) -> ExtractedLabValue? {
        // Try patterns in order of specificity
        if let result = tryPattern1(text, confidence: confidence) { return result }
        if let result = tryPattern2(text, confidence: confidence) { return result }
        return nil
    }

    /// Pattern 1 — Standard format: "TestName  Value  Unit  [Flag]  [Range]"
    /// Also handles: "TestName  Value  Unit  Range  Flag"
    private func tryPattern1(_ text: String, confidence: Double) -> ExtractedLabValue? {
        let pattern = #"^(.+?)\s+(\d+\.?\d*)\s+"# + Self.unitGroup + #"\s*(.*)$"#

        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else {
            return nil
        }

        let nsText = text as NSString
        let range = NSRange(location: 0, length: nsText.length)

        guard let match = regex.firstMatch(in: text, options: [], range: range),
              match.numberOfRanges >= 4 else {
            return nil
        }

        var testName = nsText.substring(with: match.range(at: 1)).trimmingCharacters(in: .whitespaces)
        let valueStr = nsText.substring(with: match.range(at: 2))
        let unit = nsText.substring(with: match.range(at: 3))
        let remainder = match.numberOfRanges > 4 ? nsText.substring(with: match.range(at: 4)) : ""

        guard let value = Double(valueStr) else { return nil }

        // Check if the captured "testName" is actually a status flag
        var flagHintStatus: LabStatus?
        if isStatusKeyword(testName) {
            flagHintStatus = statusFromFlagText(testName)

            // Try to find a real test name in the remainder text (after removing ranges)
            let cleanedRemainder = remainder
                .replacingOccurrences(of: #"\d+\.?\d*\s*[-–]\s*\d+\.?\d*"#, with: "", options: .regularExpression)
                .replacingOccurrences(of: #"[<>=]+"#, with: "", options: .regularExpression)
                .replacingOccurrences(of: #"\d+\.?\d*"#, with: "", options: .regularExpression)
                .trimmingCharacters(in: .whitespaces)

            if !cleanedRemainder.isEmpty && !isStatusKeyword(cleanedRemainder) {
                testName = cleanedRemainder
            } else {
                testName = "Unknown Test"
            }
        }

        let (rangeLow, rangeHigh) = parseRange(from: remainder)

        // Determine status — use flag from captured testName position if we found one,
        // otherwise use the remainder text
        let status: LabStatus
        if let hint = flagHintStatus {
            status = hint
        } else {
            status = determineStatus(value: value, low: rangeLow, high: rangeHigh, flagText: remainder)
        }

        let category = categorizeTest(testName)

        // If testName was invalid, lower confidence
        let adjustedConfidence = testName == "Unknown Test" ? min(confidence, 0.3) : confidence

        return ExtractedLabValue(
            testName: testName,
            value: value,
            unit: unit,
            normalRangeLow: rangeLow,
            normalRangeHigh: rangeHigh,
            status: status,
            category: category,
            confidence: adjustedConfidence
        )
    }

    /// Pattern 2 — Reversed format: "Flag [><=]* Value Unit [TestName]"
    /// Handles OCR output like "Normal > 39.0 mg/dL" or "Normal > 39.0 mg/dL Glucose"
    private func tryPattern2(_ text: String, confidence: Double) -> ExtractedLabValue? {
        let flagGroup = #"(Normal|High|Low|Critical|Abnormal|H|L|HH|LL|A|N|Crit)"#
        let pattern = #"^"# + flagGroup + #"\s*[><=]*\s*(\d+\.?\d*)\s+"# + Self.unitGroup + #"\s*(.*)$"#

        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else {
            return nil
        }

        let nsText = text as NSString
        let range = NSRange(location: 0, length: nsText.length)

        guard let match = regex.firstMatch(in: text, options: [], range: range),
              match.numberOfRanges >= 4 else {
            return nil
        }

        let flagText = nsText.substring(with: match.range(at: 1))
        let valueStr = nsText.substring(with: match.range(at: 2))
        let unit = nsText.substring(with: match.range(at: 3))
        let trailing = match.numberOfRanges > 4 ? nsText.substring(with: match.range(at: 4)).trimmingCharacters(in: .whitespaces) : ""

        guard let value = Double(valueStr) else { return nil }

        // Extract the test name from trailing text if present
        let testName: String
        let adjustedConfidence: Double
        if !trailing.isEmpty && !isStatusKeyword(trailing) {
            // Remove any leading range info from the trailing text to get the real test name
            let cleanedTrailing = trailing
                .replacingOccurrences(of: #"^\d+\.?\d*\s*[-–]\s*\d+\.?\d*\s*"#, with: "", options: .regularExpression)
                .trimmingCharacters(in: .whitespaces)
            if !cleanedTrailing.isEmpty && !isStatusKeyword(cleanedTrailing) {
                testName = cleanedTrailing
                adjustedConfidence = confidence
            } else {
                testName = "Unknown Test"
                adjustedConfidence = min(confidence, 0.3)
            }
        } else {
            testName = "Unknown Test"
            adjustedConfidence = min(confidence, 0.3)
        }

        let statusHint = statusFromFlagText(flagText) ?? .normal
        let (rangeLow, rangeHigh) = parseRange(from: trailing)
        let status = (rangeLow != nil || rangeHigh != nil)
            ? determineStatus(value: value, low: rangeLow, high: rangeHigh, flagText: flagText)
            : statusHint

        let category = categorizeTest(testName)

        return ExtractedLabValue(
            testName: testName,
            value: value,
            unit: unit,
            normalRangeLow: rangeLow,
            normalRangeHigh: rangeHigh,
            status: status,
            category: category,
            confidence: adjustedConfidence
        )
    }

    /// Parse a reference range string like "70-100", "<200", "4.5-11.0".
    private func parseRange(from text: String) -> (low: Double?, high: Double?) {
        let trimmed = text.trimmingCharacters(in: .whitespaces)

        // Pattern: "X-Y" or "X - Y"
        let rangePattern = #"(\d+\.?\d*)\s*[-–]\s*(\d+\.?\d*)"#
        if let regex = try? NSRegularExpression(pattern: rangePattern),
           let match = regex.firstMatch(in: trimmed, range: NSRange(location: 0, length: (trimmed as NSString).length)),
           match.numberOfRanges >= 3 {
            let lowStr = (trimmed as NSString).substring(with: match.range(at: 1))
            let highStr = (trimmed as NSString).substring(with: match.range(at: 2))
            return (Double(lowStr), Double(highStr))
        }

        // Pattern: "<X"
        let ltPattern = #"<\s*(\d+\.?\d*)"#
        if let regex = try? NSRegularExpression(pattern: ltPattern),
           let match = regex.firstMatch(in: trimmed, range: NSRange(location: 0, length: (trimmed as NSString).length)),
           match.numberOfRanges >= 2 {
            let highStr = (trimmed as NSString).substring(with: match.range(at: 1))
            return (nil, Double(highStr))
        }

        // Pattern: ">X"
        let gtPattern = #">\s*(\d+\.?\d*)"#
        if let regex = try? NSRegularExpression(pattern: gtPattern),
           let match = regex.firstMatch(in: trimmed, range: NSRange(location: 0, length: (trimmed as NSString).length)),
           match.numberOfRanges >= 2 {
            let lowStr = (trimmed as NSString).substring(with: match.range(at: 1))
            return (Double(lowStr), nil)
        }

        return (nil, nil)
    }

    /// Determine the status of a lab value based on range and flag text.
    private func determineStatus(value: Double, low: Double?, high: Double?, flagText: String) -> LabStatus {
        // Check explicit flags first
        let upperFlag = flagText.uppercased()
        if upperFlag.contains("CRITICAL") || upperFlag.contains("CRIT") { return .critical }
        if upperFlag.contains("HIGH") || upperFlag.contains(" H ") || upperFlag.hasSuffix(" H") { return .high }
        if upperFlag.contains("LOW") || upperFlag.contains(" L ") || upperFlag.hasSuffix(" L") { return .low }

        // Check against numeric range
        if let low, value < low { return .low }
        if let high, value > high { return .high }
        if low != nil || high != nil { return .normal }

        return .normal
    }

    /// Categorize a lab test by name into a LabCategory.
    private func categorizeTest(_ testName: String) -> LabCategory {
        let name = testName.lowercased()

        // Metabolic
        if name.contains("glucose") || name.contains("a1c") || name.contains("hemoglobin a") ||
           name.contains("insulin") || name.contains("bun") || name.contains("creatinine") ||
           name.contains("sodium") || name.contains("potassium") || name.contains("chloride") ||
           name.contains("co2") || name.contains("calcium") { return .metabolic }

        // Lipid
        if name.contains("cholesterol") || name.contains("triglycer") ||
           name.contains("hdl") || name.contains("ldl") || name.contains("vldl") { return .lipid }

        // CBC
        if name.contains("wbc") || name.contains("rbc") || name.contains("hemoglobin") ||
           name.contains("hematocrit") || name.contains("platelet") || name.contains("mcv") ||
           name.contains("mch") || name.contains("mchc") || name.contains("rdw") ||
           name.contains("neutrophil") || name.contains("lymphocyte") || name.contains("monocyte") { return .cbc }

        // Thyroid
        if name.contains("tsh") || name.contains("t3") || name.contains("t4") ||
           name.contains("thyroid") { return .thyroid }

        // Hormones
        if name.contains("testosterone") || name.contains("estrogen") || name.contains("estradiol") ||
           name.contains("progesterone") || name.contains("cortisol") || name.contains("dhea") ||
           name.contains("fsh") || name.contains("lh") || name.contains("prolactin") { return .hormone }

        // Vitamins
        if name.contains("vitamin") || name.contains("iron") || name.contains("ferritin") ||
           name.contains("folate") || name.contains("b12") || name.contains("zinc") ||
           name.contains("magnesium") { return .vitamin }

        // Liver
        if name.contains("alt") || name.contains("ast") || name.contains("alp") ||
           name.contains("bilirubin") || name.contains("albumin") || name.contains("ggt") ||
           name.contains("liver") { return .liver }

        // Kidney
        if name.contains("gfr") || name.contains("egfr") ||
           name.contains("uric acid") || name.contains("kidney") { return .kidney }

        return .other
    }
}
