import CarsCore
import SwiftUI

/// Nightpass-inspired design tokens: deep navy night ground, elevated indigo-navy panels,
/// crisp hairline borders, warm cream ink, amber gold primary accent, and sky blue highlight.
enum Theme {
    /// Warm amber primary accent (#FFB84D) — highlights, primary actions, due-soon warnings.
    static let gold = Color(red: 1.0, green: 0.722, blue: 0.302)

    /// Cool sky blue secondary interactive accent (#59D1FF) — selected items, info pills, links.
    static let sky = Color(red: 0.35, green: 0.82, blue: 1.0)

    /// Deep navy background behind everything (#0B1020).
    static let ground = Color(red: 0.043, green: 0.063, blue: 0.125)

    /// Elevated panels, cards, and list rows (#151C38).
    static let panel = Color(red: 0.082, green: 0.110, blue: 0.220)

    /// Slightly brighter surface for nested chips or secondary cards (#1C2547).
    static let panelElevated = Color(red: 0.110, green: 0.145, blue: 0.278)

    /// Subtle hairline outlines on cards and dividers (#2A3566).
    static let line = Color(red: 0.165, green: 0.208, blue: 0.400)

    /// Primary text (#F2EFE6).
    static let cream = Color(red: 0.949, green: 0.937, blue: 0.902)

    /// Muted secondary ink for labels and captions (#9AA6C8).
    static let muted = Color(red: 0.604, green: 0.651, blue: 0.784)

    /// Harmonized coral-red for overdue / expired states (#FF6B6B).
    static let overdue = Color(red: 1.0, green: 0.420, blue: 0.420)

    /// Harmonized emerald-sage for healthy / up-to-date states (#4ADE80).
    static let ok = Color(red: 0.290, green: 0.871, blue: 0.502)

    static func color(for urgency: UrgencyLevel) -> Color {
        switch urgency {
        case .overdue: overdue
        case .dueSoon: gold
        case .ok: ok
        case .unscheduled: muted
        }
    }

    static func symbol(for urgency: UrgencyLevel) -> String {
        switch urgency {
        case .overdue: "exclamationmark.triangle.fill"
        case .dueSoon: "clock.badge.exclamationmark.fill"
        case .ok: "checkmark.circle.fill"
        case .unscheduled: "circle.dashed"
        }
    }

    /// Subtle vehicle badge accent colors so each car in the garage is visually distinct.
    static let vehicleAccents: [(id: String, name: String, color: Color)] = [
        ("gold", "Amber", gold),
        ("sky", "Sky", sky),
        ("emerald", "Emerald", ok),
        ("coral", "Coral", overdue),
        ("lavender", "Lavender", Color(red: 0.69, green: 0.60, blue: 1.0)),
        ("silver", "Silver", Color(red: 0.78, green: 0.82, blue: 0.90)),
    ]

    static func accentColor(id: String) -> Color {
        vehicleAccents.first(where: { $0.id == id })?.color ?? gold
    }
}

extension View {
    /// Places a Form or List on the deep navy ground instead of system grey.
    func nightGround() -> some View {
        scrollContentBackground(.hidden)
            .background(Theme.ground)
    }

    /// Nightpass-style crisp bordered card surface.
    func nightCard(highlighted: Bool = false, accent: Color = Theme.sky, cornerRadius: CGFloat = 12) -> some View {
        self
            .background(
                highlighted ? accent.opacity(0.14) : Theme.panel,
                in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(highlighted ? accent : Theme.line, lineWidth: 1)
            )
    }
}
