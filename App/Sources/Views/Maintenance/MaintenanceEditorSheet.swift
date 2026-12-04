import CarsCore
import SwiftData
import SwiftUI

/// Add or edit a recurring maintenance schedule item, with quick presets.
struct MaintenanceEditorSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let vehicle: Vehicle
    let existingSchedule: MaintenanceSchedule?
    var onSaved: () -> Void

    @State private var title = ""
    @State private var category: MaintenanceCategory = .oilAndFluids
    @State private var intervalMilesText = ""
    @State private var intervalMonthsText = ""
    @State private var hasLastCompleted = false
    @State private var lastCompletedDate = Date()
    @State private var lastCompletedOdometerText = ""
    @State private var notes = ""

    init(vehicle: Vehicle, schedule: MaintenanceSchedule?, onSaved: @escaping () -> Void) {
        self.vehicle = vehicle
        self.existingSchedule = schedule
        self.onSaved = onSaved
    }

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                if existingSchedule == nil {
                    Section("Quick Presets") {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(MaintenancePresets.all) { preset in
                                    Button {
                                        applyPreset(preset)
                                    } label: {
                                        HStack(spacing: 5) {
                                            Image(systemName: preset.category.symbolName)
                                                .font(.caption2)
                                            Text(preset.title)
                                                .font(.caption.weight(.medium))
                                        }
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(Theme.panelElevated, in: Capsule())
                                        .overlay(Capsule().stroke(Theme.line, lineWidth: 1))
                                        .foregroundStyle(Theme.cream)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .listRowBackground(Theme.panel)
                }

                Section("Maintenance Item") {
                    TextField("Title (e.g. Oil & Filter Change)", text: $title)
                    Picker("Category", selection: $category) {
                        ForEach(MaintenanceCategory.allCases) { cat in
                            Label(cat.displayName, systemImage: cat.symbolName).tag(cat)
                        }
                    }
                }
                .listRowBackground(Theme.panel)

                Section {
                    HStack {
                        Text("Every Miles")
                        Spacer()
                        TextField("e.g. 5000", text: $intervalMilesText)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .monospacedDigit()
                    }
                    HStack {
                        Text("Every Months")
                        Spacer()
                        TextField("e.g. 6", text: $intervalMonthsText)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .monospacedDigit()
                    }
                } header: {
                    Text("Recurring Interval")
                } footer: {
                    Text("Set mileage, months, or both. Whichever comes first determines when service is due.")
                }
                .listRowBackground(Theme.panel)

                Section {
                    Toggle("Already completed previously", isOn: $hasLastCompleted)
                    if hasLastCompleted {
                        DatePicker("Last Done Date", selection: $lastCompletedDate, displayedComponents: .date)
                        HStack {
                            Text("Last Done Odometer")
                            Spacer()
                            TextField("Miles", text: $lastCompletedOdometerText)
                                .keyboardType(.numberPad)
                                .multilineTextAlignment(.trailing)
                                .monospacedDigit()
                        }
                    }
                } header: {
                    Text("Last Completed")
                }
                .listRowBackground(Theme.panel)

                Section("Notes") {
                    TextField("Filter part #, oil capacity, torque spec...", text: $notes, axis: .vertical)
                        .lineLimit(2...5)
                }
                .listRowBackground(Theme.panel)

                if let existing = existingSchedule {
                    Section {
                        Button(role: .destructive) {
                            modelContext.delete(existing)
                            try? modelContext.save()
                            onSaved()
                            dismiss()
                        } label: {
                            Label("Delete Schedule", systemImage: "trash")
                                .frame(maxWidth: .infinity, alignment: .center)
                        }
                    }
                    .listRowBackground(Theme.panel)
                }
            }
            .nightGround()
            .navigationTitle(existingSchedule == nil ? "Add Maintenance" : "Edit Maintenance")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .bold()
                        .disabled(!canSave)
                }
            }
            .onAppear { loadExisting() }
        }
        .preferredColorScheme(.dark)
        .tint(Theme.gold)
    }

    private func applyPreset(_ preset: MaintenancePreset) {
        title = preset.title
        category = preset.category
        intervalMilesText = preset.intervalMiles.map(String.init) ?? ""
        intervalMonthsText = preset.intervalMonths.map(String.init) ?? ""
        if notes.isEmpty { notes = preset.notes }
    }

    private func loadExisting() {
        guard let s = existingSchedule else { return }
        title = s.title
        category = s.category
        intervalMilesText = s.intervalMiles.map(String.init) ?? ""
        intervalMonthsText = s.intervalMonths.map(String.init) ?? ""
        if let date = s.lastCompletedDate {
            hasLastCompleted = true
            lastCompletedDate = date
        } else if s.lastCompletedOdometer != nil {
            hasLastCompleted = true
        }
        lastCompletedOdometerText = s.lastCompletedOdometer.map(String.init) ?? ""
        notes = s.notes
    }

    private func save() {
        let miles = Int(intervalMilesText.filter(\.isNumber))
        let months = Int(intervalMonthsText.filter(\.isNumber))
        let lastOdo = Int(lastCompletedOdometerText.filter(\.isNumber))

        let target: MaintenanceSchedule
        if let existing = existingSchedule {
            target = existing
        } else {
            target = MaintenanceSchedule(title: title, vehicle: vehicle)
            modelContext.insert(target)
        }

        target.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        target.category = category
        target.intervalMiles = (miles ?? 0) > 0 ? miles : nil
        target.intervalMonths = (months ?? 0) > 0 ? months : nil
        target.lastCompletedDate = hasLastCompleted ? lastCompletedDate : nil
        target.lastCompletedOdometer = hasLastCompleted ? lastOdo : nil
        target.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)

        try? modelContext.save()
        onSaved()
        dismiss()
    }
}
