import Foundation

public enum MaintenanceCategory: String, Codable, CaseIterable, Identifiable, Sendable {
    case oilAndFluids = "oil_and_fluids"
    case tiresAndBrakes = "tires_and_brakes"
    case filters = "filters"
    case electrical = "electrical"
    case engineAndDrivetrain = "engine_and_drivetrain"
    case inspection = "inspection"
    case bodyAndGlass = "body_and_glass"
    case other = "other"

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .oilAndFluids: "Oil & Fluids"
        case .tiresAndBrakes: "Tires & Brakes"
        case .filters: "Filters"
        case .electrical: "Battery & Electrical"
        case .engineAndDrivetrain: "Engine & Drivetrain"
        case .inspection: "Inspection"
        case .bodyAndGlass: "Wipers, Glass & Body"
        case .other: "Other"
        }
    }

    public var symbolName: String {
        switch self {
        case .oilAndFluids: "drop.fill"
        case .tiresAndBrakes: "circle.circle"
        case .filters: "wind"
        case .electrical: "bolt.batteryblock.fill"
        case .engineAndDrivetrain: "engine.combustion.fill"
        case .inspection: "checkmark.shield.fill"
        case .bodyAndGlass: "windshield.front.and.wiper"
        case .other: "wrench.and.screwdriver.fill"
        }
    }
}

public enum DocumentCategory: String, Codable, CaseIterable, Identifiable, Sendable {
    case insuranceCard = "insurance_card"
    case registration = "registration"
    case receipt = "receipt"
    case title = "title"
    case manual = "manual"
    case photo = "photo"
    case other = "other"

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .insuranceCard: "Insurance Card"
        case .registration: "Registration"
        case .receipt: "Service Receipt"
        case .title: "Title & Purchase"
        case .manual: "Manual"
        case .photo: "Vehicle Photo"
        case .other: "Other"
        }
    }

    public var symbolName: String {
        switch self {
        case .insuranceCard: "shield.lefthalf.filled"
        case .registration: "car.front.waves.up"
        case .receipt: "doc.text.fill"
        case .title: "doc.richtext.fill"
        case .manual: "book.closed.fill"
        case .photo: "photo.fill"
        case .other: "paperclip"
        }
    }
}

public enum UrgencyLevel: Int, Codable, Comparable, Sendable {
    case overdue = 0
    case dueSoon = 1
    case ok = 2
    case unscheduled = 3

    public static func < (lhs: UrgencyLevel, rhs: UrgencyLevel) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    public var label: String {
        switch self {
        case .overdue: "Overdue"
        case .dueSoon: "Due Soon"
        case .ok: "Good"
        case .unscheduled: "Not Logged"
        }
    }
}

public struct MaintenanceScheduleSnapshot: Identifiable, Hashable, Sendable {
    public let id: UUID
    public let title: String
    public let category: MaintenanceCategory
    public let intervalMiles: Int?
    public let intervalMonths: Int?
    public let lastCompletedDate: Date?
    public let lastCompletedOdometer: Int?

    public init(
        id: UUID,
        title: String,
        category: MaintenanceCategory,
        intervalMiles: Int?,
        intervalMonths: Int?,
        lastCompletedDate: Date?,
        lastCompletedOdometer: Int?
    ) {
        self.id = id
        self.title = title
        self.category = category
        self.intervalMiles = intervalMiles
        self.intervalMonths = intervalMonths
        self.lastCompletedDate = lastCompletedDate
        self.lastCompletedOdometer = lastCompletedOdometer
    }
}

public struct MaintenanceAssessment: Equatable, Sendable {
    public let urgency: UrgencyLevel
    public let nextDueDate: Date?
    public let nextDueOdometer: Int?
    public let daysRemaining: Int?
    public let milesRemaining: Int?
    public let summaryText: String

    public init(
        urgency: UrgencyLevel,
        nextDueDate: Date?,
        nextDueOdometer: Int?,
        daysRemaining: Int?,
        milesRemaining: Int?,
        summaryText: String
    ) {
        self.urgency = urgency
        self.nextDueDate = nextDueDate
        self.nextDueOdometer = nextDueOdometer
        self.daysRemaining = daysRemaining
        self.milesRemaining = milesRemaining
        self.summaryText = summaryText
    }
}

public enum MaintenanceEvaluator {
    public static let defaultDueSoonDays = 30
    public static let defaultDueSoonMiles = 500

    public static func assess(
        _ schedule: MaintenanceScheduleSnapshot,
        currentOdometer: Int,
        now: Date = Date(),
        calendar: Calendar = .current,
        dueSoonDays: Int = defaultDueSoonDays,
        dueSoonMiles: Int = defaultDueSoonMiles
    ) -> MaintenanceAssessment {
        var nextDueDate: Date?
        var daysRemaining: Int?

        if let months = schedule.intervalMonths, months > 0, let lastDate = schedule.lastCompletedDate {
            if let due = calendar.date(byAdding: .month, value: months, to: lastDate) {
                nextDueDate = due
                let startNow = calendar.startOfDay(for: now)
                let startDue = calendar.startOfDay(for: due)
                daysRemaining = calendar.dateComponents([.day], from: startNow, to: startDue).day
            }
        }

        var nextDueOdometer: Int?
        var milesRemaining: Int?

        if let interval = schedule.intervalMiles, interval > 0, let lastOdo = schedule.lastCompletedOdometer {
            let dueOdo = lastOdo + interval
            nextDueOdometer = dueOdo
            milesRemaining = dueOdo - currentOdometer
        }

        guard daysRemaining != nil || milesRemaining != nil else {
            return MaintenanceAssessment(
                urgency: .unscheduled,
                nextDueDate: nil,
                nextDueOdometer: nil,
                daysRemaining: nil,
                milesRemaining: nil,
                summaryText: "Log first service to start tracking"
            )
        }

        let dateUrgency: UrgencyLevel? = daysRemaining.map { days in
            if days < 0 { return .overdue }
            if days <= dueSoonDays { return .dueSoon }
            return .ok
        }

        let mileUrgency: UrgencyLevel? = milesRemaining.map { miles in
            if miles <= 0 { return .overdue }
            if miles <= dueSoonMiles { return .dueSoon }
            return .ok
        }

        let urgency = [dateUrgency, mileUrgency].compactMap { $0 }.min() ?? .ok

        let summary = buildSummary(
            urgency: urgency,
            daysRemaining: daysRemaining,
            milesRemaining: milesRemaining,
            nextDueDate: nextDueDate,
            nextDueOdometer: nextDueOdometer
        )

        return MaintenanceAssessment(
            urgency: urgency,
            nextDueDate: nextDueDate,
            nextDueOdometer: nextDueOdometer,
            daysRemaining: daysRemaining,
            milesRemaining: milesRemaining,
            summaryText: summary
        )
    }

    private static func buildSummary(
        urgency: UrgencyLevel,
        daysRemaining: Int?,
        milesRemaining: Int?,
        nextDueDate: Date?,
        nextDueOdometer: Int?
    ) -> String {
        switch urgency {
        case .overdue:
            var parts: [String] = []
            if let miles = milesRemaining, miles <= 0 {
                parts.append(miles == 0 ? "due now by mileage" : "\(CarsFormat.number(abs(miles))) mi")
            }
            if let days = daysRemaining, days < 0 {
                parts.append(CarsFormat.dayCount(abs(days)))
            }
            if parts.isEmpty { return "Overdue" }
            if parts == ["due now by mileage"] { return "Due now by mileage" }
            return "Overdue by " + parts.joined(separator: " · ")

        case .dueSoon, .ok:
            var parts: [String] = []
            if let miles = milesRemaining {
                parts.append("\(CarsFormat.number(miles)) mi")
            }
            if let days = daysRemaining {
                if days == 0 {
                    parts.append("today")
                } else if days <= 60 {
                    parts.append(CarsFormat.dayCount(days))
                } else if let due = nextDueDate {
                    parts.append(CarsFormat.monthYear(due))
                }
            }
            if parts.isEmpty {
                if let dueOdo = nextDueOdometer {
                    return "Due at \(CarsFormat.odometer(dueOdo))"
                }
                return "Up to date"
            }
            if parts.count == 1 && parts[0] == "today" {
                return "Due today"
            }
            return "Due in " + parts.joined(separator: " · ")

        case .unscheduled:
            return "Log first service to start tracking"
        }
    }
}
