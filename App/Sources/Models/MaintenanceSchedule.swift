import CarsCore
import Foundation
import SwiftData

/// A recurring maintenance item tracked by mileage interval, time interval, or both.
@Model
final class MaintenanceSchedule {
    var id: UUID = UUID()
    var title: String = ""
    var categoryRaw: String = MaintenanceCategory.oilAndFluids.rawValue
    var intervalMiles: Int?
    var intervalMonths: Int?
    var lastCompletedDate: Date?
    var lastCompletedOdometer: Int?
    var notes: String = ""
    var vehicle: Vehicle?

    init(
        id: UUID = UUID(),
        title: String,
        category: MaintenanceCategory = .oilAndFluids,
        intervalMiles: Int? = nil,
        intervalMonths: Int? = nil,
        lastCompletedDate: Date? = nil,
        lastCompletedOdometer: Int? = nil,
        notes: String = "",
        vehicle: Vehicle? = nil
    ) {
        self.id = id
        self.title = title
        self.categoryRaw = category.rawValue
        self.intervalMiles = intervalMiles
        self.intervalMonths = intervalMonths
        self.lastCompletedDate = lastCompletedDate
        self.lastCompletedOdometer = lastCompletedOdometer
        self.notes = notes
        self.vehicle = vehicle
    }

    var category: MaintenanceCategory {
        get { MaintenanceCategory(rawValue: categoryRaw) ?? .other }
        set { categoryRaw = newValue.rawValue }
    }

    var intervalDescription: String {
        var parts: [String] = []
        if let miles = intervalMiles, miles > 0 {
            parts.append("Every \(CarsFormat.number(miles)) mi")
        }
        if let months = intervalMonths, months > 0 {
            parts.append(months == 1 ? "Every month" : "Every \(months) mo")
        }
        return parts.isEmpty ? "One-off / custom" : parts.joined(separator: " or ")
    }

    func snapshot() -> MaintenanceScheduleSnapshot {
        MaintenanceScheduleSnapshot(
            id: id,
            title: title,
            category: category,
            intervalMiles: intervalMiles,
            intervalMonths: intervalMonths,
            lastCompletedDate: lastCompletedDate,
            lastCompletedOdometer: lastCompletedOdometer
        )
    }

    func assessment(currentOdometer: Int, now: Date = Date()) -> MaintenanceAssessment {
        MaintenanceEvaluator.assess(snapshot(), currentOdometer: currentOdometer, now: now)
    }
}
