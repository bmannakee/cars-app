import Foundation

public struct ReminderPreferences: Equatable, Codable, Sendable {
    public var enabled: Bool
    public var includeRegistration: Bool
    public var includeInspection: Bool
    public var includeInsurance: Bool
    public var includeMaintenance: Bool
    /// Days before a due date to fire reminders (e.g., [30, 7, 0]).
    public var leadDays: [Int]
    /// Local hour of day (0...23) when reminders fire.
    public var notifyHour: Int

    public init(
        enabled: Bool = false,
        includeRegistration: Bool = true,
        includeInspection: Bool = true,
        includeInsurance: Bool = true,
        includeMaintenance: Bool = true,
        leadDays: [Int] = [30, 7, 0],
        notifyHour: Int = 9
    ) {
        self.enabled = enabled
        self.includeRegistration = includeRegistration
        self.includeInspection = includeInspection
        self.includeInsurance = includeInsurance
        self.includeMaintenance = includeMaintenance
        self.leadDays = leadDays
        self.notifyHour = notifyHour
    }
}

public struct PlannedNotification: Identifiable, Equatable, Sendable {
    public let id: String
    public let vehicleID: UUID
    public let title: String
    public let body: String
    public let fireDate: Date

    public init(id: String, vehicleID: UUID, title: String, body: String, fireDate: Date) {
        self.id = id
        self.vehicleID = vehicleID
        self.title = title
        self.body = body
        self.fireDate = fireDate
    }
}

public enum ReminderPlanner {
    /// iOS allows at most 64 pending local notifications per app; keep a small buffer.
    public static let maxPendingNotifications = 60

    public static func plan(
        vehicles: [VehicleSnapshot],
        preferences: ReminderPreferences,
        now: Date = Date(),
        calendar: Calendar = .current,
        limit: Int = maxPendingNotifications
    ) -> [PlannedNotification] {
        guard preferences.enabled else { return [] }

        let uniqueLeadDays = Array(Set(preferences.leadDays.filter { $0 >= 0 })).sorted(by: >)
        guard !uniqueLeadDays.isEmpty else { return [] }

        var planned: [PlannedNotification] = []

        for vehicle in vehicles {
            if preferences.includeRegistration, let due = vehicle.plateExpiration {
                let plateSuffix = vehicle.licensePlate.isEmpty ? "" : " (\(vehicle.licensePlate))"
                planned.append(contentsOf: makeNotifications(
                    baseID: "cars-\(vehicle.id.uuidString)-reg",
                    vehicleID: vehicle.id,
                    title: "\(vehicle.displayName) — Plate Renewal",
                    itemLabel: "Registration\(plateSuffix)",
                    dueDate: due,
                    leadDays: uniqueLeadDays,
                    notifyHour: preferences.notifyHour,
                    now: now,
                    calendar: calendar
                ))
            }

            if preferences.includeInspection, let due = vehicle.inspectionExpiration {
                planned.append(contentsOf: makeNotifications(
                    baseID: "cars-\(vehicle.id.uuidString)-insp",
                    vehicleID: vehicle.id,
                    title: "\(vehicle.displayName) — Inspection Due",
                    itemLabel: "Inspection / emissions",
                    dueDate: due,
                    leadDays: uniqueLeadDays,
                    notifyHour: preferences.notifyHour,
                    now: now,
                    calendar: calendar
                ))
            }

            if preferences.includeInsurance, let due = vehicle.insuranceExpiration {
                planned.append(contentsOf: makeNotifications(
                    baseID: "cars-\(vehicle.id.uuidString)-ins",
                    vehicleID: vehicle.id,
                    title: "\(vehicle.displayName) — Insurance Renewal",
                    itemLabel: "Insurance policy",
                    dueDate: due,
                    leadDays: uniqueLeadDays,
                    notifyHour: preferences.notifyHour,
                    now: now,
                    calendar: calendar
                ))
            }

            if preferences.includeMaintenance {
                for schedule in vehicle.schedules {
                    let assessment = MaintenanceEvaluator.assess(
                        schedule,
                        currentOdometer: vehicle.odometer,
                        now: now,
                        calendar: calendar
                    )
                    if let due = assessment.nextDueDate {
                        planned.append(contentsOf: makeNotifications(
                            baseID: "cars-\(vehicle.id.uuidString)-maint-\(schedule.id.uuidString)",
                            vehicleID: vehicle.id,
                            title: "\(vehicle.displayName) — \(schedule.title)",
                            itemLabel: schedule.title,
                            dueDate: due,
                            leadDays: uniqueLeadDays,
                            notifyHour: preferences.notifyHour,
                            now: now,
                            calendar: calendar
                        ))
                    }
                }
            }
        }

        return Array(
            planned
                .sorted { lhs, rhs in
                    if lhs.fireDate != rhs.fireDate { return lhs.fireDate < rhs.fireDate }
                    return lhs.id < rhs.id
                }
                .prefix(max(0, limit))
        )
    }

    private static func makeNotifications(
        baseID: String,
        vehicleID: UUID,
        title: String,
        itemLabel: String,
        dueDate: Date,
        leadDays: [Int],
        notifyHour: Int,
        now: Date,
        calendar: Calendar
    ) -> [PlannedNotification] {
        var result: [PlannedNotification] = []
        let clampedHour = min(max(notifyHour, 0), 23)

        for offset in leadDays {
            guard let targetDay = calendar.date(byAdding: .day, value: -offset, to: dueDate) else { continue }
            var comps = calendar.dateComponents([.year, .month, .day], from: targetDay)
            comps.hour = clampedHour
            comps.minute = 0
            comps.second = 0

            guard let fireDate = calendar.date(from: comps), fireDate > now else { continue }

            let body: String
            if offset == 0 {
                body = "\(itemLabel) is due today (\(CarsFormat.shortDate(dueDate)))."
            } else {
                body = "\(itemLabel) is due in \(CarsFormat.dayCount(offset)) (\(CarsFormat.shortDate(dueDate)))."
            }

            result.append(PlannedNotification(
                id: "\(baseID)-d\(offset)",
                vehicleID: vehicleID,
                title: title,
                body: body,
                fireDate: fireDate
            ))
        }
        return result
    }
}
