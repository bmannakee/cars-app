import CarsCore
import Foundation
import SwiftData

/// A completed maintenance or repair event in a vehicle's service log.
@Model
final class ServiceRecord {
    var id: UUID = UUID()
    var date: Date = Date()
    var title: String = ""
    var categoryRaw: String = MaintenanceCategory.oilAndFluids.rawValue
    var odometer: Int?
    var cost: Double?
    var shopName: String = ""
    var notes: String = ""
    var vehicle: Vehicle?

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        title: String,
        category: MaintenanceCategory = .oilAndFluids,
        odometer: Int? = nil,
        cost: Double? = nil,
        shopName: String = "",
        notes: String = "",
        vehicle: Vehicle? = nil
    ) {
        self.id = id
        self.date = date
        self.title = title
        self.categoryRaw = category.rawValue
        self.odometer = odometer
        self.cost = cost
        self.shopName = shopName
        self.notes = notes
        self.vehicle = vehicle
    }

    var category: MaintenanceCategory {
        get { MaintenanceCategory(rawValue: categoryRaw) ?? .other }
        set { categoryRaw = newValue.rawValue }
    }
}
