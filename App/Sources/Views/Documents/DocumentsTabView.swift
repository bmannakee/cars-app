import CarsCore
import PhotosUI
import SwiftData
import SwiftUI
import UIKit

/// Vehicle document & photo gallery: insurance cards, registrations, receipts, and PDFs.
struct DocumentsTabView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.horizontalSizeClass) private var sizeClass

    let vehicle: Vehicle
    var onOpenDocument: (VehicleDocument) -> Void

    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var showPhotoPicker = false
    @State private var showCamera = false
    @State private var showFilePicker = false
    @State private var pendingAttachment: PendingAttachment?

    private struct PendingAttachment: Identifiable {
        let id = UUID()
        var title: String
        var category: DocumentCategory
        var fileExtension: String
        var isPDF: Bool
        var data: Data
    }

    private var documents: [VehicleDocument] {
        vehicle.safeDocuments
    }

    private var gridColumns: [GridItem] {
        let count = sizeClass == .regular ? 3 : 2
        return Array(repeating: GridItem(.flexible(), spacing: 12), count: count)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                SectionLabel("Documents & Photos (\(documents.count))")
                Spacer()
                Menu {
                    Button {
                        showPhotoPicker = true
                    } label: {
                        Label("Choose from Photos", systemImage: "photo.on.rectangle")
                    }

                    if UIImagePickerController.isSourceTypeAvailable(.camera) {
                        Button {
                            showCamera = true
                        } label: {
                            Label("Take Photo", systemImage: "camera")
                        }
                    }

                    Button {
                        showFilePicker = true
                    } label: {
                        Label("Import PDF or File", systemImage: "doc.badge.plus")
                    }
                } label: {
                    Label("Add", systemImage: "plus")
                        .font(.caption.bold())
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.gold)
                .foregroundStyle(Color.black)
            }

            if documents.isEmpty {
                emptyCard
            } else {
                LazyVGrid(columns: gridColumns, spacing: 12) {
                    ForEach(documents) { doc in
                        documentTile(doc)
                    }
                }
            }
        }
        .photosPicker(isPresented: $showPhotoPicker, selection: $selectedPhotoItem, matching: .images)
        .onChange(of: selectedPhotoItem) { _, item in
            guard let item else { return }
            Task {
                if let rawData = try? await item.loadTransferable(type: Data.self) {
                    let compressed = compressIfImage(rawData)
                    pendingAttachment = PendingAttachment(
                        title: "Insurance Card",
                        category: .insuranceCard,
                        fileExtension: "jpg",
                        isPDF: false,
                        data: compressed
                    )
                }
                selectedPhotoItem = nil
            }
        }
        .fullScreenCover(isPresented: $showCamera) {
            CameraPicker { data in
                pendingAttachment = PendingAttachment(
                    title: "Photo",
                    category: .insuranceCard,
                    fileExtension: "jpg",
                    isPDF: false,
                    data: data
                )
            }
            .ignoresSafeArea()
        }
        .sheet(isPresented: $showFilePicker) {
            FileAttachmentPicker { picked in
                pendingAttachment = PendingAttachment(
                    title: picked.title,
                    category: picked.isPDF ? .registration : .receipt,
                    fileExtension: picked.fileExtension,
                    isPDF: picked.isPDF,
                    data: picked.data
                )
            }
        }
        .sheet(item: $pendingAttachment) { pending in
            SaveAttachmentSheet(
                initialTitle: pending.title,
                initialCategory: pending.category,
                isPDF: pending.isPDF,
                fileData: pending.data
            ) { title, category, notes in
                let doc = VehicleDocument(
                    title: title,
                    category: category,
                    fileExtension: pending.fileExtension,
                    isPDF: pending.isPDF,
                    notes: notes,
                    fileData: pending.data,
                    vehicle: vehicle
                )
                modelContext.insert(doc)
                try? modelContext.save()
            }
        }
    }

    private var emptyCard: some View {
        VStack(spacing: 12) {
            Image(systemName: "doc.viewfinder")
                .font(.largeTitle)
                .foregroundStyle(Theme.sky)
            Text("No Documents Attached")
                .font(.headline)
                .foregroundStyle(Theme.cream)
            Text("Keep insurance cards, registration scans, service receipts, and manuals synced across your devices.")
                .font(.caption)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 340)

            HStack(spacing: 10) {
                Button {
                    showPhotoPicker = true
                } label: {
                    Label("Add Photo", systemImage: "photo")
                        .font(.caption.bold())
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.gold)
                .foregroundStyle(Color.black)

                Button {
                    showFilePicker = true
                } label: {
                    Label("Import PDF", systemImage: "doc")
                        .font(.caption.bold())
                }
                .buttonStyle(.bordered)
                .tint(Theme.sky)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .nightCard()
    }

    private func documentTile(_ doc: VehicleDocument) -> some View {
        Button {
            onOpenDocument(doc)
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                ZStack {
                    Theme.ground

                    if !doc.isPDF, let data = doc.fileData, let image = UIImage(data: data) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                    } else {
                        VStack(spacing: 6) {
                            Image(systemName: doc.isPDF ? "doc.richtext.fill" : doc.category.symbolName)
                                .font(.title)
                                .foregroundStyle(Theme.sky)
                            Text(doc.isPDF ? "PDF" : doc.fileExtension.uppercased())
                                .font(.caption2.bold())
                                .foregroundStyle(Theme.muted)
                        }
                    }
                }
                .frame(height: 112)
                .frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text(doc.title)
                        .font(.subheadline.bold())
                        .foregroundStyle(Theme.cream)
                        .lineLimit(1)
                    HStack(spacing: 4) {
                        Image(systemName: doc.category.symbolName)
                            .font(.caption2)
                            .foregroundStyle(Theme.gold)
                        Text(doc.category.displayName)
                            .font(.caption2)
                            .foregroundStyle(Theme.muted)
                            .lineLimit(1)
                    }
                    Text(CarsFormat.shortDate(doc.addedAt))
                        .font(.caption2)
                        .monospacedDigit()
                        .foregroundStyle(Theme.muted.opacity(0.8))
                }
            }
            .padding(10)
            .nightCard()
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button(role: .destructive) {
                modelContext.delete(doc)
                try? modelContext.save()
            } label: {
                Label("Delete Document", systemImage: "trash")
            }
        }
    }

    private func compressIfImage(_ data: Data) -> Data {
        guard let image = UIImage(data: data) else { return data }
        let maxDimension: CGFloat = 2048
        let size = image.size
        let scale = min(1.0, maxDimension / max(size.width, size.height))
        if scale < 1.0 {
            let newSize = CGSize(width: size.width * scale, height: size.height * scale)
            let renderer = UIGraphicsImageRenderer(size: newSize)
            let resized = renderer.image { _ in
                image.draw(in: CGRect(origin: .zero, size: newSize))
            }
            return resized.jpegData(compressionQuality: 0.82) ?? data
        }
        return image.jpegData(compressionQuality: 0.82) ?? data
    }
}

private struct SaveAttachmentSheet: View {
    @Environment(\.dismiss) private var dismiss

    @State private var title: String
    @State private var category: DocumentCategory
    @State private var notes = ""

    let isPDF: Bool
    let fileData: Data
    var onConfirm: (String, DocumentCategory, String) -> Void

    init(
        initialTitle: String,
        initialCategory: DocumentCategory,
        isPDF: Bool,
        fileData: Data,
        onConfirm: @escaping (String, DocumentCategory, String) -> Void
    ) {
        self._title = State(initialValue: initialTitle)
        self._category = State(initialValue: initialCategory)
        self.isPDF = isPDF
        self.fileData = fileData
        self.onConfirm = onConfirm
    }

    var body: some View {
        NavigationStack {
            Form {
                if !isPDF, let image = UIImage(data: fileData) {
                    Section {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 200)
                            .frame(maxWidth: .infinity)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .listRowBackground(Theme.panel)
                }

                Section("Document Details") {
                    TextField("Title", text: $title)
                    Picker("Category", selection: $category) {
                        ForEach(DocumentCategory.allCases) { cat in
                            Label(cat.displayName, systemImage: cat.symbolName).tag(cat)
                        }
                    }
                    TextField("Notes (optional)", text: $notes, axis: .vertical)
                        .lineLimit(2...4)
                }
                .listRowBackground(Theme.panel)
            }
            .nightGround()
            .navigationTitle("Save Attachment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
                        onConfirm(cleanTitle.isEmpty ? category.displayName : cleanTitle, category, notes.trimmingCharacters(in: .whitespacesAndNewlines))
                        dismiss()
                    }
                    .bold()
                }
            }
        }
        .preferredColorScheme(.dark)
        .tint(Theme.gold)
    }
}
