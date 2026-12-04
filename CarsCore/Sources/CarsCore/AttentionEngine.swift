import Foundation

public struct VehicleSnapshot: Identifiable, Hashable, Sendable {
    public let id: UUID
    public let displayName: String
    public let driverName: String
    public let licensePlate: String
    public let odometer: Int
    public let plateExpiration: Date?
    public let inspectionExpiration: Date?
    public let insuranceExpiration: Date?
    public let schedules: [MaintenanceScheduleSnapshot]

    public init(
        id: UUID,
        displayName: String,
        driverName: String,
        licensePlate: String,
        odometer: Int,
        plateExpiration: Date?,
        inspectionExpiration: Date?,
        insuranceExpiration: Date?,
        schedules: [MaintenanceScheduleSnapshot]
    ) {
        self.id = id
        self.displayName = displayName
        self.driverName = driverName
        self.licensePlate = licensePlate
        self.odometer = odometer
        self.plateExpiration = plateExpiration
        self.inspectionExpiration = inspectionExpiration
        self.insuranceExpiration = insuranceExpiration
        self.schedules = schedules
    }
}

public enum AttentionKind: Hashable, Sendable {
    case registrationExpiration
    case inspectionExpiration
    case insuranceExpiration
    case maintenance(scheduleID: UUID, category: MaintenanceCategory)

    public var symbolName: String {
        switch self {
        case .registrationExpiration: "car.front.waves.up"
        case .inspectionExpiration: "checkmark.shield.fill"
        case .insuranceExpiration: "shield.lefthalf.filled"
        case .maintenance(_, let category): category.symbolName
        }
    }
}

public struct AttentionItem: Identifiable, Equatable, Sendable {
    public let id: String
    public let vehicleID: UUID
    public let vehicleName: String
    public let driverName: String
    public let kind: AttentionKind
    public let title: String
    public let detail: String
    public let urgency: UrgencyLevel
    public let dueDate: Date?
    public let daysRemaining: Int?
    public let milesRemaining: Int?

    public init(
        id: String,
        vehicleID: UUID,
        vehicleName: String,
        driverName: String,
        kind: AttentionKind,
        title: String,
        detail: String,
        urgency: UrgencyLevel,
        dueDate: Date?,
        daysRemaining: Int?,
        milesRemaining: Int?
    ) {
        self.id = id
        self.vehicleID = vehicleID
        self.vehicleName = vehicleName
        self.driverName = driverName
        self.kind = kind
        self.title = title
        self.detail = detail
        self.urgency = urgency
        self.dueDate = dueDate
        self.daysRemaining = daysRemaining
        self.milesRemaining = milesRemaining
    }
}

public enum AttentionEngine {
    public static let defaultExpirationLeadDays = 45

    public static func evaluateDate(
        _ dueDate: Date?,
        now: Date = Date(),
        calendar: Calendar = .current,
        leadDays: Int = defaultExpirationLeadDays
    ) -> (urgency: UrgencyLevel, daysRemaining: Int?) {
        guard let dueDate else { return (.unscheduled, nil) }
        let startNow = calendar.startOfDay(for: now)
        let startDue = calendar.startOfDay(for: dueDate)
        let days = calendar.dateComponents([.day], from: startNow, to: startDue).day ?? 0
        if days < 0 { return (.overdue, days) }
        if days <= leadDays { return (.dueSoon, days) }
        return (.ok, days)
    }

    public static func vehicleUrgency(
        _ vehicle: VehicleSnapshot,
        now: Date = Date(),
        calendar: Calendar = .current,
        expirationLeadDays: Int = defaultExpirationLeadDays,
        maintenanceLeadDays: Int = MaintenanceEvaluator.defaultDueSoonDays,
        maintenanceLeadMiles: Int = MaintenanceEvaluator.defaultDueSoonMiles
    ) -> UrgencyLevel {
        var levels: [UrgencyLevel] = []

        for date in [vehicle.plateExpiration, vehicle.inspectionExpiration, vehicle.insuranceExpiration] {
            let (level, _) = evaluateDate(date, now: now, calendar: calendar, leadDays: expirationLeadDays)
            if level != .unscheduled { levels.append(level) }
        }

        for schedule in vehicle.schedules {
            let assessment = MaintenanceEvaluator.assess(
                schedule,
                currentOdometer: vehicle.odometer,
                now: now,
                calendar: calendar,
                dueSoonDays: maintenanceLeadDays,
                dueSoonMiles: maintenanceLeadMiles
            )
            if assessment.urgency != .unscheduled {
                levels.append(assessment.urgency)
            }
        }

        return levels.min() ?? .ok
    }

    /// Returns all overdue and due-soon items across the garage, ordered most urgent first.
    public static func evaluate(
        vehicles: [VehicleSnapshot],
        now: Date = Date(),
        calendar: Calendar = .current,
        expirationLeadDays: Int = defaultExpirationLeadDays,
        maintenanceLeadDays: Int = MaintenanceEvaluator.defaultDueSoonDays,
        maintenanceLeadMiles: Int = MaintenanceEvaluator.defaultDueSoonMiles
    ) -> [AttentionItem] {
        var items: [AttentionItem] = []

        for vehicle in vehicles {
            if let item = expirationItem(
                vehicle: vehicle,
                date: vehicle.plateExpiration,
                kind: .registrationExpiration,
                title: vehicle.licensePlate.isEmpty ? "Plate & Registration" : "Plate \(vehicle.licensePlate)",
                now: now,
                calendar: calendar,
                leadDays: expirationLeadDays
            ) {
                items.append(item)
            }

            if let item = expirationItem(
                vehicle: vehicle,
                date: vehicle.inspectionExpiration,
                kind: .inspectionExpiration,
                title: "Inspection / Emissions",
                now: now,
                calendar: calendar,
                leadDays: expirationLeadDays
            ) {
                items.append(item)
            }

            if let item = expirationItem(
                vehicle: vehicle,
                date: vehicle.insuranceExpiration,
                kind: .insuranceExpiration,
                title: "Insurance Renewal",
                now: now,
                calendar: calendar,
                leadDays: expirationLeadDays
            ) {
                items.append(item)
            }

            for schedule in vehicle.schedules {
                let assessment = MaintenanceEvaluator.assess(
                    schedule,
                    currentOdometer: vehicle.odometer,
                    now: now,
                    calendar: calendar,
                    dueSoonDays: maintenanceLeadDays,
                    dueSoonMiles: maintenanceLeadMiles
                )
                if assessment.urgency == .overdue || assessment.urgency == .dueSoon {
                    items.append(AttentionItem(
                        id: "\(vehicle.id.uuidString)-maint-\(schedule.id.uuidString)",
                        vehicleID: vehicle.id,
                        vehicleName: vehicle.displayName,
                        driverName: vehicle.driverName,
                        kind: .maintenance(scheduleID: schedule.id, category: schedule.category),
                        title: schedule.title,
                        detail: assessment.summaryText,
                        urgency: assessment.urgency,
                        dueDate: assessment.nextDueDate,
                        daysRemaining: assessment.daysRemaining,
                        milesRemaining: assessment.milesRemaining
                    ))
                }
            }
        }

        return items.sorted { lhs, rhs in
            if lhs.urgency != rhs.urgency { return lhs.urgency < rhs.urgency }
            let lDays = lhs.daysRemaining ?? Int.max
            let rDays = rhs.daysRemaining ?? Int.max
            if lDays != rDays { return lDays < rDays }
            let lMiles = lhs.milesRemaining ?? Int.max
            let rMiles = rhs.milesRemaining ?? Int.max
            if lMiles != rMiles { return lMiles < rMiles }
            return lhs.vehicleName.localizedCaseInsensitiveCompare(rhs.vehicleName) == .orderedAscending
        }
    }

    private static func expirationItem(
        vehicle: VehicleSnapshot,
        date: Date?,
        kind: AttentionKind,
        title: String,
        now: Date,
        calendar: Calendar,
        leadDays: Int
    ) -> AttentionItem? {
        guard let date else { return nil }
        let (urgency, daysOpt) = evaluateDate(date, now: now, calendar: calendar, leadDays: leadDays)
        guard let days = daysOpt, urgency == .overdue || urgency == .dueSoon else { return nil }

        let detail: String
        if days < 0 {
            detail = "Expired \(CarsFormat.dayCount(abs(days))) ago · \(CarsFormat.shortDate(date))"
        } else if days == 0 {
            detail = "Expires today · \(CarsFormat.shortDate(date))"
        } else {
            detail = "Expires in \(CarsFormat.dayCount(days)) · \(CarsFormat.shortDate(date))"
        }

        let suffix: String = switch kind {
        case .registrationExpiration: "reg"
        case .inspectionExpiration: "insp"
        case .insuranceExpiration: "ins"
        case .maintenance: "maint"
        }

        return AttentionItem(
            id: "\(vehicle.id.uuidString)-\(suffix)",
            vehicleID: vehicle.id,
            vehicleName: vehicle.displayName,
            driverName: vehicle.driverName,
            kind: kind,
            title: title,
            detail: detail,
            urgency: urgency,
            dueDate: date,
            daysRemaining: days,
            milesRemaining: nil
        )
    }
}
