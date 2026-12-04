import CarsCore
import Foundation
import SwiftData

/// A photo or PDF attachment stored alongside a vehicle (insurance card, registration, receipt, etc.).
@Model
final class VehicleDocument {
    var id: UUID = UUID()
    var title: String = ""
    var categoryRaw: String = DocumentCategory.other.rawValue
    var fileExtension: String = "jpg"
    var isPDF: Bool = false
    var addedAt: Date = Date()
    var notes: String = ""

    @Attribute(.externalStorage)
    var fileData: Data?

    var vehicle: Vehicle?

    init(
        id: UUID = UUID(),
        title: String,
        category: DocumentCategory = .other,
        fileExtension: String = "jpg",
        isPDF: Bool = false,
        addedAt: Date = Date(),
        notes: String = "",
        fileData: Data? = nil,
        vehicle: Vehicle? = nil
    ) {
        self.id = id
        self.title = title
        self.categoryRaw = category.rawValue
        self.fileExtension = fileExtension
        self.isPDF = isPDF
        self.addedAt = addedAt
        self.notes = notes
        self.fileData = fileData
        self.vehicle = vehicle
    }

    var category: DocumentCategory {
        get { DocumentCategory(rawValue: categoryRaw) ?? .other }
        set { categoryRaw = newValue.rawValue }
    }
}
