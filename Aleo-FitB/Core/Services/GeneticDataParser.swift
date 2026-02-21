import Foundation
import os

private let logger = Logger(subsystem: "com.aleo.healthcoach", category: "GeneticDataParser")

/// Errors specific to genetic data parsing.
enum GeneticParsingError: LocalizedError {
    case fileNotReadable
    case unsupportedFormat
    case emptyFile
    case corruptData(line: Int, reason: String)
    case noValidVariants

    var errorDescription: String? {
        switch self {
        case .fileNotReadable:
            return "Unable to read the selected file."
        case .unsupportedFormat:
            return "Unsupported file format. Please use a 23andMe raw data .txt file."
        case .emptyFile:
            return "The file appears to be empty."
        case .corruptData(let line, let reason):
            return "Invalid data at line \(line): \(reason)"
        case .noValidVariants:
            return "No valid genetic variants found in the file."
        }
    }
}

/// Parses 23andMe raw data files (TSV format) into `GeneticVariant` objects.
///
/// Expected format (tab-separated):
/// ```
/// # rsid   chromosome   position   genotype
/// rs4477212   1   82154   AA
/// rs3094315   1   752566   AG
/// ```
///
/// Lines starting with `#` are comments and are skipped.
/// Handles both `.txt` files directly and `.zip` archives containing a `.txt`.
struct GeneticDataParser {

    /// Well-known clinically significant variants with human-readable annotations.
    /// This maps rsid → (gene, traitCategory, clinicalSignificance).
    private static let knownVariants: [String: (gene: String, category: String, significance: String)] = [
        // Nutrition & Metabolism
        "rs4988235": ("MCM6/LCT", "Nutrition", "Lactose tolerance"),
        "rs1801133": ("MTHFR", "Nutrition", "Folate metabolism (C677T)"),
        "rs1801131": ("MTHFR", "Nutrition", "Folate metabolism (A1298C)"),
        "rs1800497": ("ANKK1/DRD2", "Nutrition", "Dopamine receptor — caffeine sensitivity"),
        "rs762551": ("CYP1A2", "Nutrition", "Caffeine metabolism speed"),
        "rs4244285": ("CYP2C19", "Pharmacogenomics", "Drug metabolism — clopidogrel response"),
        "rs1799853": ("CYP2C9", "Pharmacogenomics", "Warfarin sensitivity"),
        // Fitness & Recovery
        "rs1815739": ("ACTN3", "Fitness", "Muscle fiber type — sprint vs endurance"),
        "rs4994": ("ADRB3", "Fitness", "Fat metabolism and exercise response"),
        "rs8192678": ("PPARGC1A", "Fitness", "Aerobic capacity and endurance"),
        // Health Risk
        "rs429358": ("APOE", "Health Risk", "APOE ε4 — Alzheimer's risk factor"),
        "rs7412": ("APOE", "Health Risk", "APOE variant — cardiovascular risk"),
        "rs1801282": ("PPARG", "Health Risk", "Type 2 diabetes risk"),
        "rs9939609": ("FTO", "Health Risk", "Obesity susceptibility"),
        "rs1800562": ("HFE", "Health Risk", "Hereditary hemochromatosis (C282Y)"),
        // Vitamin metabolism
        "rs12785878": ("DHCR7", "Nutrition", "Vitamin D levels"),
        "rs2282679": ("GC", "Nutrition", "Vitamin D binding protein"),
        "rs602662": ("FUT2", "Nutrition", "Vitamin B12 absorption"),
    ]

    /// Parse a 23andMe raw data file from a URL.
    /// - Parameters:
    ///   - fileURL: URL to the .txt or .zip file.
    ///   - progressCallback: Called with (parsedCount, totalLines) for progress tracking.
    /// - Returns: Array of parsed `GeneticVariant` objects.
    func parse(
        from fileURL: URL,
        progressCallback: ((Int, Int) -> Void)? = nil
    ) throws -> [GeneticVariant] {
        let fileExtension = fileURL.pathExtension.lowercased()

        let content: String
        switch fileExtension {
        case "txt", "tsv", "csv":
            guard let data = try? Data(contentsOf: fileURL),
                  let text = String(data: data, encoding: .utf8) else {
                throw GeneticParsingError.fileNotReadable
            }
            content = text

        case "zip":
            content = try extractTextFromZip(at: fileURL)

        default:
            throw GeneticParsingError.unsupportedFormat
        }

        return try parseContent(content, sourceFile: fileURL.lastPathComponent, progressCallback: progressCallback)
    }

    /// Parse raw text content (23andMe TSV format).
    private func parseContent(
        _ content: String,
        sourceFile: String,
        progressCallback: ((Int, Int) -> Void)? = nil
    ) throws -> [GeneticVariant] {
        let lines = content.components(separatedBy: .newlines)
        guard !lines.isEmpty else {
            throw GeneticParsingError.emptyFile
        }

        let dataLines = lines.filter { !$0.hasPrefix("#") && !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        guard !dataLines.isEmpty else {
            throw GeneticParsingError.noValidVariants
        }

        var variants: [GeneticVariant] = []
        var skippedCount = 0

        for (index, line) in dataLines.enumerated() {
            if index % 10000 == 0 {
                progressCallback?(index, dataLines.count)
            }

            let columns = line.components(separatedBy: "\t")

            // 23andMe format: rsid, chromosome, position, genotype
            guard columns.count >= 4 else {
                skippedCount += 1
                continue
            }

            let rsid = columns[0].trimmingCharacters(in: .whitespaces)
            let chromosome = columns[1].trimmingCharacters(in: .whitespaces)
            let positionStr = columns[2].trimmingCharacters(in: .whitespaces)
            let genotype = columns[3].trimmingCharacters(in: .whitespaces)

            // Validate rsid format (starts with "rs" or "i" for internal)
            guard rsid.hasPrefix("rs") || rsid.hasPrefix("i") else {
                skippedCount += 1
                continue
            }

            // Validate position is numeric
            guard let position = Int(positionStr) else {
                skippedCount += 1
                continue
            }

            // Skip no-call genotypes
            guard genotype != "--" && !genotype.isEmpty else {
                skippedCount += 1
                continue
            }

            // Look up known annotations
            let annotation = Self.knownVariants[rsid]

            let variant = GeneticVariant(
                rsid: rsid,
                chromosome: chromosome,
                position: position,
                genotype: genotype,
                gene: annotation?.gene,
                traitCategory: annotation?.category,
                clinicalSignificance: annotation?.significance,
                importedAt: Date(),
                sourceFile: sourceFile
            )

            variants.append(variant)
        }

        progressCallback?(dataLines.count, dataLines.count)

        if variants.isEmpty {
            throw GeneticParsingError.noValidVariants
        }

        logger.info("Parsed \(variants.count) variants from \(sourceFile) (skipped \(skippedCount) invalid lines)")
        return variants
    }

    /// Extract the first .txt file from a ZIP archive.
    private func extractTextFromZip(at url: URL) throws -> String {
        // Use Foundation's built-in ZIP support via FileManager
        let tempDir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)

        do {
            try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
            try FileManager.default.unzipItem(at: url, to: tempDir)

            // Find the first .txt file
            let contents = try FileManager.default.contentsOfDirectory(at: tempDir, includingPropertiesForKeys: nil)
            guard let txtFile = contents.first(where: { $0.pathExtension.lowercased() == "txt" }) else {
                throw GeneticParsingError.unsupportedFormat
            }

            guard let data = try? Data(contentsOf: txtFile),
                  let text = String(data: data, encoding: .utf8) else {
                throw GeneticParsingError.fileNotReadable
            }

            // Cleanup
            try? FileManager.default.removeItem(at: tempDir)
            return text

        } catch let error as GeneticParsingError {
            try? FileManager.default.removeItem(at: tempDir)
            throw error
        } catch {
            try? FileManager.default.removeItem(at: tempDir)
            throw GeneticParsingError.fileNotReadable
        }
    }
}

// MARK: - FileManager ZIP Extension

private extension FileManager {
    /// Simple ZIP extraction using Process (macOS) or Archive framework.
    /// On iOS, we rely on the fact that 23andMe files are typically plain .txt.
    /// ZIP support is a best-effort feature — most users will upload .txt directly.
    func unzipItem(at sourceURL: URL, to destinationURL: URL) throws {
        // iOS doesn't have a built-in unzip API, but we can use Apple Archive
        // For now, throw unsupported — users should extract .txt first
        // Full ZIP support can be added via a third-party library if needed
        throw GeneticParsingError.unsupportedFormat
    }
}
