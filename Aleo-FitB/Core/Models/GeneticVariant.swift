import Foundation
import SwiftData

@Model
final class GeneticVariant {
    @Attribute(.unique) var id: String
    var rsid: String
    var chromosome: String
    var position: Int
    var genotype: String
    var gene: String?
    var traitCategory: String?
    var clinicalSignificance: String?
    var importedAt: Date
    var sourceFile: String?

    // MARK: - Computed Helpers

    /// Whether this variant has known clinical significance.
    var isSignificant: Bool {
        clinicalSignificance != nil && clinicalSignificance?.isEmpty == false
    }

    // MARK: - Init

    init(
        id: String = UUID().uuidString,
        rsid: String,
        chromosome: String,
        position: Int,
        genotype: String,
        gene: String? = nil,
        traitCategory: String? = nil,
        clinicalSignificance: String? = nil,
        importedAt: Date = Date(),
        sourceFile: String? = nil
    ) {
        self.id = id
        self.rsid = rsid
        self.chromosome = chromosome
        self.position = position
        self.genotype = genotype
        self.gene = gene
        self.traitCategory = traitCategory
        self.clinicalSignificance = clinicalSignificance
        self.importedAt = importedAt
        self.sourceFile = sourceFile
    }
}
