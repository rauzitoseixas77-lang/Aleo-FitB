import SwiftUI
import PhotosUI
import UniformTypeIdentifiers

struct LabImportView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(AppContainer.self) private var container

    @State private var showCamera = false
    @State private var showPhotoPicker = false
    @State private var showFilePicker = false
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var importState: LabImportState = .idle
    @State private var extractedValues: [ExtractedLabValue] = []
    @State private var errorMessage: String?
    @State private var showReview = false

    private enum LabImportState {
        case idle
        case processing
        case extracted
        case error
    }

    var body: some View {
        ZStack {
            AleoTheme.background
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: AleoTheme.spacingLG) {
                    headerSection
                    importOptionsSection

                    if importState == .processing {
                        processingSection
                    }

                    if importState == .error, let errorMessage {
                        errorSection(errorMessage)
                    }

                    tipsSection
                }
                .padding(AleoTheme.spacingLG)
            }
        }
        .navigationTitle("Lab Results")
        .navigationBarTitleDisplayMode(.inline)
        .photosPicker(
            isPresented: $showPhotoPicker,
            selection: $selectedPhotoItem,
            matching: .images
        )
        .onChange(of: selectedPhotoItem) { _, newValue in
            if let newValue {
                handlePhotoSelection(newValue)
            }
        }
        .fileImporter(
            isPresented: $showFilePicker,
            allowedContentTypes: [.pdf],
            allowsMultipleSelection: false
        ) { result in
            handlePDFSelection(result)
        }
        .fullScreenCover(isPresented: $showCamera) {
            CameraView { image in
                showCamera = false
                if let image {
                    processImage(image)
                }
            }
        }
        .navigationDestination(isPresented: $showReview) {
            LabReviewView(
                extractedValues: $extractedValues,
                onSave: saveLabResults
            )
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        AleoCard {
            VStack(spacing: AleoTheme.spacingMD) {
                Image(systemName: "doc.text.viewfinder")
                    .font(.system(size: 48))
                    .foregroundStyle(AleoTheme.primaryOrange)

                Text("Import Lab Results")
                    .font(AleoTheme.titleFont)
                    .foregroundStyle(AleoTheme.textPrimary)

                Text("Take a photo of your lab report or upload a PDF. We'll extract the values using OCR for your review.")
                    .font(AleoTheme.bodyFont)
                    .foregroundStyle(AleoTheme.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
    }

    // MARK: - Import Options

    private var importOptionsSection: some View {
        VStack(spacing: AleoTheme.spacingSM) {
            importOptionButton(
                icon: "camera.fill",
                title: "Take Photo",
                subtitle: "Capture your lab report"
            ) {
                showCamera = true
            }

            importOptionButton(
                icon: "photo.fill",
                title: "Photo Library",
                subtitle: "Select from saved photos"
            ) {
                showPhotoPicker = true
            }

            importOptionButton(
                icon: "doc.fill",
                title: "PDF File",
                subtitle: "Upload a PDF lab report"
            ) {
                showFilePicker = true
            }
        }
    }

    private func importOptionButton(
        icon: String,
        title: String,
        subtitle: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            AleoCard {
                HStack(spacing: AleoTheme.spacingMD) {
                    Image(systemName: icon)
                        .foregroundStyle(AleoTheme.primaryOrange)
                        .font(.system(size: 24))
                        .frame(width: 32)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .font(AleoTheme.headlineFont)
                            .foregroundStyle(AleoTheme.textPrimary)
                        Text(subtitle)
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textSecondary)
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .foregroundStyle(AleoTheme.textTertiary)
                        .font(.system(size: 14))
                }
            }
        }
    }

    // MARK: - Processing

    private var processingSection: some View {
        AleoCard {
            VStack(spacing: AleoTheme.spacingMD) {
                ProgressView()
                    .tint(AleoTheme.primaryOrange)
                    .scaleEffect(1.2)

                Text("Extracting lab values...")
                    .font(AleoTheme.headlineFont)
                    .foregroundStyle(AleoTheme.textPrimary)

                Text("Using OCR to read your lab report")
                    .font(AleoTheme.captionFont)
                    .foregroundStyle(AleoTheme.textSecondary)
            }
        }
    }

    // MARK: - Error

    private func errorSection(_ message: String) -> some View {
        AleoCard {
            VStack(spacing: AleoTheme.spacingMD) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 36))
                    .foregroundStyle(AleoTheme.destructive)

                Text("Extraction Failed")
                    .font(AleoTheme.headlineFont)
                    .foregroundStyle(AleoTheme.textPrimary)

                Text(message)
                    .font(AleoTheme.bodyFont)
                    .foregroundStyle(AleoTheme.textSecondary)
                    .multilineTextAlignment(.center)

                AleoButton("Try Again", style: .secondary) {
                    importState = .idle
                    errorMessage = nil
                }
            }
        }
    }

    // MARK: - Tips

    private var tipsSection: some View {
        AleoCard {
            VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
                Text("Tips for best results")
                    .font(AleoTheme.headlineFont)
                    .foregroundStyle(AleoTheme.textPrimary)

                VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
                    tipRow(icon: "sun.max.fill", text: "Ensure good lighting when taking photos")
                    tipRow(icon: "rectangle.portrait", text: "Keep the page flat and fully visible")
                    tipRow(icon: "textformat", text: "Make sure text is sharp and readable")
                    tipRow(icon: "checkmark.circle", text: "You can edit extracted values before saving")
                }
            }
        }
    }

    private func tipRow(icon: String, text: String) -> some View {
        HStack(spacing: AleoTheme.spacingSM) {
            Image(systemName: icon)
                .foregroundStyle(AleoTheme.primaryOrange)
                .font(.system(size: 14))
                .frame(width: 20)

            Text(text)
                .font(AleoTheme.captionFont)
                .foregroundStyle(AleoTheme.textSecondary)
        }
    }

    // MARK: - Handlers

    private func handlePhotoSelection(_ item: PhotosPickerItem) {
        Task {
            guard let data = try? await item.loadTransferable(type: Data.self),
                  let image = UIImage(data: data) else {
                errorMessage = "Unable to load the selected photo."
                importState = .error
                return
            }
            processImage(image)
        }
    }

    private func handlePDFSelection(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let fileURL = urls.first else { return }
            guard fileURL.startAccessingSecurityScopedResource() else {
                errorMessage = "Unable to access the selected file."
                importState = .error
                return
            }

            Task {
                defer { fileURL.stopAccessingSecurityScopedResource() }
                importState = .processing

                let service = LabParsingService()
                do {
                    let values = try await service.extractFromPDF(at: fileURL)
                    extractedValues = values
                    importState = .extracted
                    showReview = true
                } catch {
                    errorMessage = error.localizedDescription
                    importState = .error
                }
            }

        case .failure(let error):
            errorMessage = error.localizedDescription
            importState = .error
        }
    }

    private func processImage(_ image: UIImage) {
        Task {
            importState = .processing

            let service = LabParsingService()
            do {
                let values = try await service.extractFromImage(image)
                extractedValues = values
                importState = .extracted
                showReview = true
            } catch {
                errorMessage = error.localizedDescription
                importState = .error
            }
        }
    }

    private func saveLabResults(_ values: [ExtractedLabValue], collectedAt: Date) {
        Task {
            let service = LabParsingService()
            let labResults = service.convertToLabResults(values, collectedAt: collectedAt)
            do {
                try await container.healthDataStore.saveLabs(labResults)
                importState = .idle
                extractedValues = []
            } catch {
                errorMessage = error.localizedDescription
                importState = .error
            }
        }
    }
}

// MARK: - Simple Camera View (UIViewControllerRepresentable)

struct CameraView: UIViewControllerRepresentable {
    let onCapture: (UIImage?) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onCapture: onCapture)
    }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onCapture: (UIImage?) -> Void

        init(onCapture: @escaping (UIImage?) -> Void) {
            self.onCapture = onCapture
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            let image = info[.originalImage] as? UIImage
            onCapture(image)
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            onCapture(nil)
        }
    }
}
