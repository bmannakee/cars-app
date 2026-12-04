import Foundation
import Testing
@testable import CarsCore

@Suite("MaintenanceEvaluator")
struct MaintenanceStatusTests {
    private let calendar: Calendar = {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0)!
        return cal
    }()

    private func date(_ y: Int, _ m: Int, _ d: Int) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: 12))!
    }

    @Test("Unscheduled when never completed")
    func unscheduled() {
        let sched = MaintenanceScheduleSnapshot(
            id: UUID(),
            title: "Oil Change",
            category: .oilAndFluids,
            intervalMiles: 5_000,
            intervalMonths: 6,
            lastCompletedDate: nil,
            lastCompletedOdometer: nil
        )
        let res = MaintenanceEvaluator.assess(sched, currentOdometer: 25_000, now: date(2026, 6, 1), calendar: calendar)
        #expect(res.urgency == .unscheduled)
        #expect(res.nextDueDate == nil)
        #expect(res.nextDueOdometer == nil)
    }

    @Test("Overdue by mileage triggers overdue even when date is fine")
    func overdueByMileage() {
        let sched = MaintenanceScheduleSnapshot(
            id: UUID(),
            title: "Oil Change",
            category: .oilAndFluids,
            intervalMiles: 5_000,
            intervalMonths: 6,
            lastCompletedDate: date(2026, 4, 1),
            lastCompletedOdometer: 40_000
        )
        let res = MaintenanceEvaluator.assess(sched, currentOdometer: 45_350, now: date(2026, 6, 1), calendar: calendar)
        #expect(res.urgency == .overdue)
        #expect(res.milesRemaining == -350)
        #expect(res.nextDueOdometer == 45_000)
        #expect(res.summaryText.contains("Overdue"))
        #expect(res.summaryText.contains("350 mi"))
    }

    @Test("Due soon by date triggers dueSoon even when mileage is fine")
    func dueSoonByDate() {
        let sched = MaintenanceScheduleSnapshot(
            id: UUID(),
            title: "Wiper Blades",
            category: .bodyAndGlass,
            intervalMiles: nil,
            intervalMonths: 12,
            lastCompletedDate: date(2025, 6, 15),
            lastCompletedOdometer: nil
        )
        let res = MaintenanceEvaluator.assess(sched, currentOdometer: 30_000, now: date(2026, 6, 1), calendar: calendar)
        #expect(res.urgency == .dueSoon)
        #expect(res.daysRemaining == 14)
        #expect(res.summaryText == "Due in 14 days")
    }

    @Test("OK when both mileage and date have plenty of room")
    func healthySchedule() {
        let sched = MaintenanceScheduleSnapshot(
            id: UUID(),
            title: "Tire Rotation",
            category: .tiresAndBrakes,
            intervalMiles: 6_000,
            intervalMonths: 6,
            lastCompletedDate: date(2026, 5, 1),
            lastCompletedOdometer: 20_000
        )
        let res = MaintenanceEvaluator.assess(sched, currentOdometer: 21_500, now: date(2026, 6, 1), calendar: calendar)
        #expect(res.urgency == .ok)
        #expect(res.milesRemaining == 4_500)
        #expect(res.daysRemaining ?? 0 > 120)
    }
}
