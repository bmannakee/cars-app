import PDFKit
import SwiftUI
import UIKit
import UniformTypeIdentifiers

/// Captures a photo via the device camera (for insurance cards, registrations, receipts).
struct CameraPicker: UIViewControllerRepresentable {
    var onImagePicked: (Data) -> Void
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraPicker

        init(parent: CameraPicker) {
            self.parent = parent
        }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {
            if let image = info[.originalImage] as? UIImage,
               let data = image.jpegData(compressionQuality: 0.82)
            {
                parent.onImagePicked(data)
            }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

/// Imports a PDF or image file from the iOS Files app.
struct FileAttachmentPicker: UIViewControllerRepresentable {
    struct PickedFile {
        let title: String
        let fileExtension: String
        let isPDF: Bool
        let data: Data
    }

    var onFilePicked: (PickedFile) -> Void

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.pdf, .image], asCopy: true)
        picker.allowsMultipleSelection = false
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onFilePicked: onFilePicked)
    }

    final class Coordinator: NSObject, UIDocumentPickerDelegate {
        let onFilePicked: (PickedFile) -> Void

        init(onFilePicked: @escaping (PickedFile) -> Void) {
            self.onFilePicked = onFilePicked
        }

        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            guard let url = urls.first else { return }
            let accessed = url.startAccessingSecurityScopedResource()
            defer { if accessed { url.stopAccessingSecurityScopedResource() } }

            guard let data = try? Data(contentsOf: url) else { return }
            let ext = url.pathExtension.lowercased()
            let isPDF = ext == "pdf"
            let title = url.deletingPathExtension().lastPathComponent
            onFilePicked(PickedFile(
                title: title.isEmpty ? "Document" : title,
                fileExtension: ext.isEmpty ? (isPDF ? "pdf" : "jpg") : ext,
                isPDF: isPDF,
                data: data
            ))
        }
    }
}

/// Inline PDF renderer for viewing attached PDFs (insurance policies, registration renewals, manuals).
struct PDFKitView: UIViewRepresentable {
    let data: Data

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.displayMode = .singlePageContinuous
        view.displayDirection = .vertical
        view.backgroundColor = UIColor(red: 0.043, green: 0.063, blue: 0.125, alpha: 1)
        view.document = PDFDocument(data: data)
        return view
    }

    func updateUIView(_ uiView: PDFView, context: Context) {
        if uiView.document?.dataRepresentation() != data {
            uiView.document = PDFDocument(data: data)
        }
    }
}
