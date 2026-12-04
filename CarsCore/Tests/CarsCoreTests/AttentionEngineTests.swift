import Foundation
import Testing
@testable import CarsCore

@Suite("AttentionEngine")
struct AttentionEngineTests {
    private let calendar: Calendar = {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0)!
        return cal
    }()

    private func date(_ y: Int, _ m: Int, _ d: Int) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: 12))!
    }

    @Test("Sorts overdue ahead of dueSoon and filters out OK items")
    func evaluatesAndSorts() {
        let now = date(2026, 6, 1)
        let v1 = VehicleSnapshot(
            id: UUID(),
            displayName: "2022 Subaru Outback",
            driverName: "Brian",
            licensePlate: "AZX-4821",
            odometer: 42_000,
            plateExpiration: date(2026, 6, 20), // due soon (19 days)
            inspectionExpiration: date(2027, 2, 1), // ok
            insuranceExpiration: date(2026, 5, 25), // overdue (-7 days)
            schedules: [
                MaintenanceScheduleSnapshot(
                    id: UUID(),
                    title: "Oil Change",
                    category: .oilAndFluids,
                    intervalMiles: 5_000,
                    intervalMonths: 6,
                    lastCompletedDate: date(2026, 5, 1),
                    lastCompletedOdometer: 41_000 // ok
                )
            ]
        )

        let items = AttentionEngine.evaluate(vehicles: [v1], now: now, calendar: calendar)
        #expect(items.count == 2)
        #expect(items[0].urgency == .overdue)
        #expect(items[0].kind == .insuranceExpiration)
        #expect(items[1].urgency == .dueSoon)
        #expect(items[1].kind == .registrationExpiration)
        #expect(AttentionEngine.vehicleUrgency(v1, now: now, calendar: calendar) == .overdue)
    }
}
