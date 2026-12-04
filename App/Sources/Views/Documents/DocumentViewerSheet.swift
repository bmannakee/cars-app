import CarsCore
import SwiftData
import SwiftUI
import UIKit

/// Full-screen document viewer for images (zoomable) and PDFs, with share & delete actions.
struct DocumentViewerSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let document: VehicleDocument

    @State private var zoomScale: CGFloat = 1.0
    @State private var shareURL: URL?

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.ground.ignoresSafeArea()

                if let data = document.fileData {
                    if document.isPDF {
                        PDFKitView(data: data)
                            .ignoresSafeArea(edges: .bottom)
                    } else if let uiImage = UIImage(data: data) {
                        ScrollView([.horizontal, .vertical], showsIndicators: false) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFit()
                                .scaleEffect(zoomScale)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .gesture(
                                    MagnifyGesture()
                                        .onChanged { value in
                                            zoomScale = min(max(1.0, value.magnification), 4.0)
                                        }
                                )
                                .onTapGesture(count: 2) {
                                    withAnimation(.spring(duration: 0.25)) {
                                        zoomScale = zoomScale > 1.0 ? 1.0 : 2.2
                                    }
                                }
                                .padding()
                        }
                    } else {
                        ContentUnavailableView("Preview Unavailable", systemImage: "doc.questionmark")
                    }
                } else {
                    ContentUnavailableView("No File Data", systemImage: "exclamationmark.triangle")
                }
            }
            .navigationTitle(document.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if let url = shareURL {
                        ShareLink(item: url) {
                            Image(systemName: "square.and.arrow.up")
                                .foregroundStyle(Theme.sky)
                        }
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: 14) {
                        Button(role: .destructive) {
                            modelContext.delete(document)
                            try? modelContext.save()
                            dismiss()
                        } label: {
                            Image(systemName: "trash")
                                .foregroundStyle(Theme.overdue)
                        }

                        Button("Done") { dismiss() }
                            .bold()
                            .foregroundStyle(Theme.gold)
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                if !document.notes.isEmpty {
                    Text(document.notes)
                        .font(.caption)
                        .foregroundStyle(Theme.cream)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .background(Theme.panel.opacity(0.95))
                        .overlay(Rectangle().frame(height: 1).foregroundStyle(Theme.line), alignment: .top)
                }
            }
            .onAppear { prepareShareFile() }
        }
        .preferredColorScheme(.dark)
        .tint(Theme.gold)
    }

    private func prepareShareFile() {
        guard let data = document.fileData else { return }
        let safeName = document.title
            .replacingOccurrences(of: "/", with: "-")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let base = safeName.isEmpty ? "Document" : safeName
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("\(base).\(document.fileExtension)")
        if (try? data.write(to: url)) != nil {
            shareURL = url
        }
    }
}
