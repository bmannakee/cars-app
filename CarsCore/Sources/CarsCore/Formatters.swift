import Foundation

public enum CarsFormat {
    public static func number(_ value: Int) -> String {
        value.formatted(.number)
    }

    public static func odometer(_ miles: Int) -> String {
        "\(miles.formatted(.number)) mi"
    }

    public static func currency(_ amount: Double) -> String {
        amount.formatted(.currency(code: "USD"))
    }

    public static func dayCount(_ days: Int) -> String {
        days == 1 ? "1 day" : "\(days) days"
    }

    public static func shortDate(_ date: Date) -> String {
        date.formatted(date: .abbreviated, time: .omitted)
    }

    public static func monthYear(_ date: Date) -> String {
        date.formatted(.dateTime.month(.abbreviated).year())
    }

    public static func relativeExpiration(days: Int) -> String {
        if days < 0 {
            return "Expired \(dayCount(abs(days))) ago"
        } else if days == 0 {
            return "Expires today"
        } else if days == 1 {
            return "Expires tomorrow"
        } else {
            return "In \(dayCount(days))"
        }
    }

    public static func normalizedPlate(_ raw: String) -> String {
        raw.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
    }
}
