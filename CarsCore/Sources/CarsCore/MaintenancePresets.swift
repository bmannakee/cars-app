import Foundation

public struct MaintenancePreset: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let category: MaintenanceCategory
    public let intervalMiles: Int?
    public let intervalMonths: Int?
    public let notes: String

    public init(
        id: String,
        title: String,
        category: MaintenanceCategory,
        intervalMiles: Int?,
        intervalMonths: Int?,
        notes: String = ""
    ) {
        self.id = id
        self.title = title
        self.category = category
        self.intervalMiles = intervalMiles
        self.intervalMonths = intervalMonths
        self.notes = notes
    }

    public var intervalDescription: String {
        var parts: [String] = []
        if let miles = intervalMiles {
            parts.append("Every \(CarsFormat.number(miles)) mi")
        }
        if let months = intervalMonths {
            parts.append(months == 1 ? "Every month" : "Every \(months) mo")
        }
        return parts.joined(separator: " or ")
    }
}

public enum MaintenancePresets {
    public static let all: [MaintenancePreset] = [
        MaintenancePreset(
            id: "oil-change",
            title: "Oil & Filter Change",
            category: .oilAndFluids,
            intervalMiles: 5_000,
            intervalMonths: 6,
            notes: "Synthetic motor oil and filter replacement."
        ),
        MaintenancePreset(
            id: "tire-rotation",
            title: "Tire Rotation",
            category: .tiresAndBrakes,
            intervalMiles: 5_000,
            intervalMonths: 6,
            notes: "Rotate tires and check tread depth & pressure."
        ),
        MaintenancePreset(
            id: "cabin-air-filter",
            title: "Cabin Air Filter",
            category: .filters,
            intervalMiles: 15_000,
            intervalMonths: 12
        ),
        MaintenancePreset(
            id: "engine-air-filter",
            title: "Engine Air Filter",
            category: .filters,
            intervalMiles: 15_000,
            intervalMonths: 18
        ),
        MaintenancePreset(
            id: "wiper-blades",
            title: "Wiper Blades",
            category: .bodyAndGlass,
            intervalMiles: nil,
            intervalMonths: 12
        ),
        MaintenancePreset(
            id: "brake-inspection",
            title: "Brake Pad & Rotor Inspection",
            category: .tiresAndBrakes,
            intervalMiles: 15_000,
            intervalMonths: 12
        ),
        MaintenancePreset(
            id: "wheel-alignment",
            title: "Wheel Alignment",
            category: .tiresAndBrakes,
            intervalMiles: 15_000,
            intervalMonths: 12
        ),
        MaintenancePreset(
            id: "battery-check",
            title: "12V Battery Test",
            category: .electrical,
            intervalMiles: nil,
            intervalMonths: 24
        ),
        MaintenancePreset(
            id: "brake-fluid",
            title: "Brake Fluid Flush",
            category: .oilAndFluids,
            intervalMiles: 30_000,
            intervalMonths: 36
        ),
        MaintenancePreset(
            id: "coolant-flush",
            title: "Coolant Flush",
            category: .oilAndFluids,
            intervalMiles: 50_000,
            intervalMonths: 60
        ),
        MaintenancePreset(
            id: "transmission-fluid",
            title: "Transmission Fluid",
            category: .engineAndDrivetrain,
            intervalMiles: 60_000,
            intervalMonths: 60
        ),
        MaintenancePreset(
            id: "spark-plugs",
            title: "Spark Plugs",
            category: .engineAndDrivetrain,
            intervalMiles: 60_000,
            intervalMonths: 60
        ),
    ]

    /// Default starter bundle offered when creating a new vehicle.
    public static let starterBundle: [MaintenancePreset] = Array(all.prefix(5))
}
