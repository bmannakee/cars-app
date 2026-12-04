import CarsCore
import Foundation
import Observation
import UserNotifications

@MainActor
@Observable
final class NotificationManager {
    private static let prefsKey = "cars.reminderPreferences.v1"

    var preferences: ReminderPreferences {
        didSet { savePreferences() }
    }
    var blocked = false
    var scheduledCount = 0

    init() {
        if let data = UserDefaults.standard.data(forKey: Self.prefsKey),
           let decoded = try? JSONDecoder().decode(ReminderPreferences.self, from: data)
        {
            self.preferences = decoded
        } else {
            self.preferences = ReminderPreferences()
        }
    }

    func setEnabled(_ on: Bool, vehicles: [VehicleSnapshot]) async {
        if on {
            let granted = await requestAuthorization()
            if !granted {
                preferences.enabled = false
                blocked = true
                await refresh(vehicles: vehicles)
                return
            }
            blocked = false
            preferences.enabled = true
        } else {
            preferences.enabled = false
        }
        await refresh(vehicles: vehicles)
    }

    func refresh(vehicles: [VehicleSnapshot]) async {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        blocked = settings.authorizationStatus == .denied

        let pending = await center.pendingNotificationRequests()
        let ownedIDs = pending.map(\.identifier).filter { $0.hasPrefix("cars-") }
        if !ownedIDs.isEmpty {
            center.removePendingNotificationRequests(withIdentifiers: ownedIDs)
        }

        guard preferences.enabled, settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional else {
            scheduledCount = 0
            return
        }

        let plan = ReminderPlanner.plan(vehicles: vehicles, preferences: preferences)
        var added = 0

        for item in plan {
            let content = UNMutableNotificationContent()
            content.title = item.title
            content.body = item.body
            content.sound = .default

            let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: item.fireDate)
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
            let request = UNNotificationRequest(identifier: item.id, content: content, trigger: trigger)

            do {
                try await center.add(request)
                added += 1
            } catch {
                // Best effort; keep scheduling remaining notifications.
            }
        }

        scheduledCount = added
    }

    private func requestAuthorization() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .denied:
            return false
        case .notDetermined:
            return (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
        @unknown default:
            return false
        }
    }

    private func savePreferences() {
        if let data = try? JSONEncoder().encode(preferences) {
            UserDefaults.standard.set(data, forKey: Self.prefsKey)
        }
    }
}
