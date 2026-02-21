import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct GeneticImportView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(AppContainer.self) private var container
    @Query private var preferences: [UserPreferences]
    private var userPrefs: UserPreferences? { preferences.first }

    @State private var showFilePicker = false
    @State private var importState: ImportState = .idle
    @State private var importedCount: Int = 0
    @State private var significantCount: Int = 0
    @State private var errorMessage: String?
    @State private var parsedProgress: (current: Int, total: Int) = (0, 0)

    private enum ImportState {
        case idle
        case parsing
        case saving
        case success
        case error
    }

    var body: some View {
        ZStack {
            AleoTheme.background
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: AleoTheme.spacingLG) {
                    headerSection
                    statusSection
                    if userPrefs?.geneticDataImported == true {
                        importedDataSection
                    }
                    instructionsSection
                }
                .padding(AleoTheme.spacingLG)
            }
        }
        .navigationTitle("Genetic Data")
        .navigationBarTitleDisplayMode(.inline)
        .fileImporter(
            isPresented: $showFilePicker,
            allowedContentTypes: [.plainText, .commaSeparatedText, .tabSeparatedText],
            allowsMultipleSelection: false
        ) { result in
            handleFileSelection(result)
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        AleoCard {
            VStack(spacing: AleoTheme.spacingMD) {
                Image(systemName: "dna")
                    .font(.system(size: 48))
                    .foregroundStyle(AleoTheme.primaryOrange)

                Text("Import Genetic Data")
                    .font(AleoTheme.titleFont)
                    .foregroundStyle(AleoTheme.textPrimary)

                Text("Upload your 23andMe raw data file to unlock personalized health insights based on your genetic profile.")
                    .font(AleoTheme.bodyFont)
                    .foregroundStyle(AleoTheme.textSecondary)
                    .multilineTextAlignment(.center)

                if importState == .idle || importState == .error {
                    AleoButton("Select File", style: .primary) {
                        showFilePicker = true
                    }
                }
            }
        }
    }

    // MARK: - Status

    @ViewBuilder
    private var statusSection: some View {
        switch importState {
        case .parsing:
            AleoCard {
                VStack(spacing: AleoTheme.spacingMD) {
                    ProgressView()
                        .tint(AleoTheme.primaryOrange)
                        .scaleEffect(1.2)

                    Text("Parsing genetic data...")
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(AleoTheme.textPrimary)

                    if parsedProgress.total > 0 {
                        let progress = Double(parsedProgress.current) / Double(parsedProgress.total)
                        ProgressView(value: progress)
                            .tint(AleoTheme.primaryOrange)

                        Text("\(parsedProgress.current.formatted()) of \(parsedProgress.total.formatted()) variants")
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textSecondary)
                    }
                }
            }

        case .saving:
            AleoCard {
                VStack(spacing: AleoTheme.spacingMD) {
                    ProgressView()
                        .tint(AleoTheme.primaryOrange)
                        .scaleEffect(1.2)

                    Text("Saving to database...")
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(AleoTheme.textPrimary)
                }
            }

        case .success:
            AleoCard {
                VStack(spacing: AleoTheme.spacingMD) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(AleoTheme.success)

                    Text("Import Complete!")
                        .font(AleoTheme.titleFont)
                        .foregroundStyle(AleoTheme.textPrimary)

                    VStack(spacing: AleoTheme.spacingSM) {
                        HStack {
                            Text("Total variants imported:")
                                .font(AleoTheme.bodyFont)
                                .foregroundStyle(AleoTheme.textSecondary)
                            Spacer()
                            Text(importedCount.formatted())
                                .font(AleoTheme.headlineFont)
                                .foregroundStyle(AleoTheme.textPrimary)
                        }

                        HStack {
                            Text("Clinically significant:")
                                .font(AleoTheme.bodyFont)
                                .foregroundStyle(AleoTheme.textSecondary)
                            Spacer()
                            Text(significantCount.formatted())
                                .font(AleoTheme.headlineFont)
                                .foregroundStyle(AleoTheme.primaryOrange)
                        }
                    }
                }
            }

        case .error:
            if let errorMessage {
                AleoCard {
                    VStack(spacing: AleoTheme.spacingMD) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 36))
                            .foregroundStyle(AleoTheme.destructive)

                        Text("Import Failed")
                            .font(AleoTheme.headlineFont)
                            .foregroundStyle(AleoTheme.textPrimary)

                        Text(errorMessage)
                            .font(AleoTheme.bodyFont)
                            .foregroundStyle(AleoTheme.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                }
            }

        case .idle:
            EmptyView()
        }
    }

    // MARK: - Imported Data Summary

    private var importedDataSection: some View {
        AleoCard {
            VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
                HStack {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(AleoTheme.success)
                    Text("Genetic Data Imported")
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(AleoTheme.textPrimary)
                }

                Text("Your genetic data is being used to personalize your health insights. You can re-import to update.")
                    .font(AleoTheme.captionFont)
                    .foregroundStyle(AleoTheme.textSecondary)
            }
        }
    }

    // MARK: - Instructions

    private var instructionsSection: some View {
        AleoCard {
            VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
                Text("How to get your data")
                    .font(AleoTheme.headlineFont)
                    .foregroundStyle(AleoTheme.textPrimary)

                VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
                    InstructionStep(number: 1, text: "Log in to your 23andMe account")
                    InstructionStep(number: 2, text: "Go to Settings → 23andMe Data")
                    InstructionStep(number: 3, text: "Download your raw data (.txt file)")
                    InstructionStep(number: 4, text: "Open the .txt file here in Aleo")
                }

                Text("Your genetic data stays on your device and is never uploaded to any server.")
                    .font(AleoTheme.captionFont)
                    .foregroundStyle(AleoTheme.textTertiary)
                    .padding(.top, AleoTheme.spacingXS)
            }
        }
    }

    // MARK: - File Handling

    private func handleFileSelection(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let fileURL = urls.first else { return }

            // Ensure we have access to the file
            guard fileURL.startAccessingSecurityScopedResource() else {
                errorMessage = "Unable to access the selected file."
                importState = .error
                return
            }

            Task {
                defer { fileURL.stopAccessingSecurityScopedResource() }
                await performImport(from: fileURL)
            }

        case .failure(let error):
            errorMessage = error.localizedDescription
            importState = .error
        }
    }

    private func performImport(from fileURL: URL) async {
        importState = .parsing

        do {
            let parser = GeneticDataParser()
            let variants = try parser.parse(from: fileURL) { current, total in
                parsedProgress = (current, total)
            }

            importState = .saving

            // Save in batches to avoid memory pressure
            let batchSize = 1000
            for batchStart in stride(from: 0, to: variants.count, by: batchSize) {
                let batchEnd = min(batchStart + batchSize, variants.count)
                let batch = Array(variants[batchStart..<batchEnd])
                try await container.healthDataStore.saveGeneticVariants(batch)
            }

            // Update preferences
            userPrefs?.geneticDataImported = true
            modelContext.saveQuietly()

            importedCount = variants.count
            significantCount = variants.filter { $0.isSignificant }.count
            importState = .success

        } catch {
            errorMessage = error.localizedDescription
            importState = .error
        }
    }
}

// MARK: - Instruction Step

private struct InstructionStep: View {
    let number: Int
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: AleoTheme.spacingSM) {
            Text("\(number)")
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .frame(width: 24, height: 24)
                .background(AleoTheme.primaryOrange)
                .clipShape(Circle())

            Text(text)
                .font(AleoTheme.bodyFont)
                .foregroundStyle(AleoTheme.textSecondary)
        }
    }
}
