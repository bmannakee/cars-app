import Foundation
import Testing
@testable import CarsCore

@Suite("ReminderPlanner")
struct ReminderPlannerTests {
    private let calendar: Calendar = {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0)!
        return cal
    }()

    private func date(_ y: Int, _ m: Int, _ d: Int, hour: Int = 8) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: hour))!
    }

    @Test("Returns empty when disabled")
    func disabledReturnsEmpty() {
        let v = VehicleSnapshot(
            id: UUID(),
            displayName: "Outback",
            driverName: "Brian",
            licensePlate: "ABC-123",
            odometer: 10_000,
            plateExpiration: date(2026, 7, 15),
            inspectionExpiration: nil,
            insuranceExpiration: nil,
            schedules: []
        )
        let plan = ReminderPlanner.plan(vehicles: [v], preferences: ReminderPreferences(enabled: false), now: date(2026, 6, 1), calendar: calendar)
        #expect(plan.isEmpty)
    }

    @Test("Plans only future reminders sorted chronologically and respects limit")
    func plansFutureReminders() {
        let now = date(2026, 6, 1, hour: 12)
        let v = VehicleSnapshot(
            id: UUID(),
            displayName: "Outback",
            driverName: "Brian",
            licensePlate: "ABC-123",
            odometer: 10_000,
            plateExpiration: date(2026, 6, 15), // 30d before is in past, 7d & 0d are in future
            inspectionExpiration: nil,
            insuranceExpiration: date(2026, 8, 1), // all 3 offsets in future
            schedules: []
        )

        let prefs = ReminderPreferences(enabled: true, leadDays: [30, 7, 0], notifyHour: 9)
        let plan = ReminderPlanner.plan(vehicles: [v], preferences: prefs, now: now, calendar: calendar)

        #expect(plan.count == 5)
        for i in 1..<plan.count {
            #expect(plan[i - 1].fireDate <= plan[i].fireDate)
        }
        #expect(plan.allSatisfy { $0.fireDate > now })

        let capped = ReminderPlanner.plan(vehicles: [v], preferences: prefs, now: now, calendar: calendar, limit: 2)
        #expect(capped.count == 2)
    }
}
