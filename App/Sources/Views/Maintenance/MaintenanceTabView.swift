import CarsCore
import SwiftData
import SwiftUI

/// Maintenance schedule tab for a vehicle: sorted by urgency with one-tap "Log" completion.
struct MaintenanceTabView: View {
    @Environment(\.modelContext) private var modelContext

    let vehicle: Vehicle
    var onDataChanged: () -> Void

    @State private var showAddSchedule = false
    @State private var editingSchedule: MaintenanceSchedule?
    @State private var loggingSchedule: MaintenanceSchedule?

    private var assessedSchedules: [(schedule: MaintenanceSchedule, assessment: MaintenanceAssessment)] {
        vehicle.safeSchedules
            .map { ($0, $0.assessment(currentOdometer: vehicle.odometer)) }
            .sorted { lhs, rhs in
                if lhs.assessment.urgency != rhs.assessment.urgency {
                    return lhs.assessment.urgency < rhs.assessment.urgency
                }
                let lDays = lhs.assessment.daysRemaining ?? Int.max
                let rDays = rhs.assessment.daysRemaining ?? Int.max
                if lDays != rDays { return lDays < rDays }
                return lhs.schedule.title.localizedCaseInsensitiveCompare(rhs.schedule.title) == .orderedAscending
            }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                SectionLabel("Recurring Maintenance (\(assessedSchedules.count))")
                Spacer()
                Button {
                    showAddSchedule = true
                } label: {
                    Label("Add Item", systemImage: "plus")
                        .font(.caption.bold())
                }
                .buttonStyle(.bordered)
                .tint(Theme.gold)
            }

            if assessedSchedules.isEmpty {
                emptyCard
            } else {
                VStack(spacing: 10) {
                    ForEach(assessedSchedules, id: \.schedule.id) { entry in
                        scheduleCard(entry.schedule, assessment: entry.assessment)
                    }
                }
            }
        }
        .sheet(isPresented: $showAddSchedule) {
            MaintenanceEditorSheet(vehicle: vehicle, schedule: nil, onSaved: onDataChanged)
        }
        .sheet(item: $editingSchedule) { schedule in
            MaintenanceEditorSheet(vehicle: vehicle, schedule: schedule, onSaved: onDataChanged)
        }
        .sheet(item: $loggingSchedule) { schedule in
            LogServiceSheet(vehicle: vehicle, schedule: schedule, onSaved: onDataChanged)
        }
    }

    private var emptyCard: some View {
        VStack(spacing: 12) {
            Image(systemName: "calendar.badge.clock")
                .font(.largeTitle)
                .foregroundStyle(Theme.gold)
            Text("No Maintenance Schedules")
                .font(.headline)
                .foregroundStyle(Theme.cream)
            Text("Track oil changes, tire rotations, filters, brakes, and fluid flushes by miles or months.")
                .font(.caption)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 320)

            HStack(spacing: 10) {
                Button {
                    addStarterBundle()
                } label: {
                    Label("Add Standard Set", systemImage: "sparkles")
                        .font(.caption.bold())
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.gold)
                .foregroundStyle(Color.black)

                Button {
                    showAddSchedule = true
                } label: {
                    Label("Custom Item", systemImage: "plus")
                        .font(.caption.bold())
                }
                .buttonStyle(.bordered)
                .tint(Theme.sky)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .nightCard()
    }

    private func scheduleCard(_ schedule: MaintenanceSchedule, assessment: MaintenanceAssessment) -> some View {
        let color = Theme.color(for: assessment.urgency)
        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: schedule.category.symbolName)
                    .font(.body)
                    .foregroundStyle(color)
                    .frame(width: 32, height: 32)
                    .background(color.opacity(0.15), in: RoundedRectangle(cornerRadius: 8))

                VStack(alignment: .leading, spacing: 2) {
                    Text(schedule.title)
                        .font(.subheadline.bold())
                        .foregroundStyle(Theme.cream)
                    Text(schedule.intervalDescription)
                        .font(.caption)
                        .foregroundStyle(Theme.muted)
                }

                Spacer(minLength: 4)

                UrgencyBadge(urgency: assessment.urgency)
            }

            HStack(alignment: .center, spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(assessment.summaryText)
                        .font(.caption.bold())
                        .monospacedDigit()
                        .foregroundStyle(color)

                    if let lastDate = schedule.lastCompletedDate {
                        let odoSuffix = schedule.lastCompletedOdometer.map { " · \(CarsFormat.odometer($0))" } ?? ""
                        Text("Last done \(CarsFormat.shortDate(lastDate))\(odoSuffix)")
                            .font(.caption2)
                            .monospacedDigit()
                            .foregroundStyle(Theme.muted)
                    }
                }

                Spacer(minLength: 8)

                Button {
                    loggingSchedule = schedule
                } label: {
                    Label("Log", systemImage: "checkmark")
                        .font(.caption.bold())
                }
                .buttonStyle(.borderedProminent)
                .tint(assessment.urgency == .overdue || assessment.urgency == .dueSoon ? Theme.gold : Theme.panelElevated)
                .foregroundStyle(assessment.urgency == .overdue || assessment.urgency == .dueSoon ? Color.black : Theme.cream)
            }

            if !schedule.notes.isEmpty {
                Text(schedule.notes)
                    .font(.caption)
                    .foregroundStyle(Theme.muted)
            }
        }
        .padding(12)
        .nightCard(
            highlighted: assessment.urgency == .overdue,
            accent: assessment.urgency == .overdue ? Theme.overdue : Theme.sky
        )
        .contentShape(RoundedRectangle(cornerRadius: 12))
        .onTapGesture {
            editingSchedule = schedule
        }
        .contextMenu {
            Button {
                loggingSchedule = schedule
            } label: {
                Label("Log Service Now", systemImage: "checkmark.circle")
            }
            Button {
                editingSchedule = schedule
            } label: {
                Label("Edit Schedule", systemImage: "pencil")
            }
            Divider()
            Button(role: .destructive) {
                modelContext.delete(schedule)
                try? modelContext.save()
                onDataChanged()
            } label: {
                Label("Delete Schedule", systemImage: "trash")
            }
        }
    }

    private func addStarterBundle() {
        for preset in MaintenancePresets.starterBundle {
            let item = MaintenanceSchedule(
                title: preset.title,
                category: preset.category,
                intervalMiles: preset.intervalMiles,
                intervalMonths: preset.intervalMonths,
                notes: preset.notes,
                vehicle: vehicle
            )
            modelContext.insert(item)
        }
        try? modelContext.save()
        onDataChanged()
    }
}
