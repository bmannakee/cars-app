import CarsCore
import SwiftData
import SwiftUI

/// Logs a completed service event (standalone, completing a schedule, or editing an existing record).
struct LogServiceSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let vehicle: Vehicle
    let linkedSchedule: MaintenanceSchedule?
    let existingRecord: ServiceRecord?
    var onSaved: () -> Void

    @State private var date = Date()
    @State private var title = ""
    @State private var category: MaintenanceCategory = .oilAndFluids
    @State private var odometerText = ""
    @State private var costText = ""
    @State private var shopName = ""
    @State private var notes = ""
    @State private var updateVehicleOdometer = true

    init(vehicle: Vehicle, schedule: MaintenanceSchedule?, onSaved: @escaping () -> Void) {
        self.vehicle = vehicle
        self.linkedSchedule = schedule
        self.existingRecord = nil
        self.onSaved = onSaved
    }

    init(vehicle: Vehicle, existingRecord: ServiceRecord, onSaved: @escaping () -> Void) {
        self.vehicle = vehicle
        self.linkedSchedule = nil
        self.existingRecord = existingRecord
        self.onSaved = onSaved
    }

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Service Details") {
                    TextField("Service Title (e.g. Oil Change)", text: $title)
                    Picker("Category", selection: $category) {
                        ForEach(MaintenanceCategory.allCases) { cat in
                            Label(cat.displayName, systemImage: cat.symbolName).tag(cat)
                        }
                    }
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                }
                .listRowBackground(Theme.panel)

                Section("Mileage & Cost") {
                    HStack {
                        Text("Odometer (mi)")
                        Spacer()
                        TextField("Optional", text: $odometerText)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .monospacedDigit()
                    }
                    HStack {
                        Text("Total Cost ($)")
                        Spacer()
                        TextField("0.00", text: $costText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .monospacedDigit()
                    }
                    TextField("Shop / Mechanic (or DIY)", text: $shopName)

                    if existingRecord == nil {
                        Toggle("Update vehicle odometer if higher", isOn: $updateVehicleOdometer)
                    }
                }
                .listRowBackground(Theme.panel)

                Section("Notes") {
                    TextField("Parts used, warranty notes, invoice #...", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
                .listRowBackground(Theme.panel)

                if let existing = existingRecord {
                    Section {
                        Button(role: .destructive) {
                            modelContext.delete(existing)
                            try? modelContext.save()
                            onSaved()
                            dismiss()
                        } label: {
                            Label("Delete Service Record", systemImage: "trash")
                                .frame(maxWidth: .infinity, alignment: .center)
                        }
                    }
                    .listRowBackground(Theme.panel)
                }
            }
            .nightGround()
            .navigationTitle(existingRecord == nil ? "Log Service" : "Edit Service")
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
            .onAppear { populateInitialValues() }
        }
        .preferredColorScheme(.dark)
        .tint(Theme.gold)
    }

    private func populateInitialValues() {
        if let rec = existingRecord {
            date = rec.date
            title = rec.title
            category = rec.category
            odometerText = rec.odometer.map(String.init) ?? ""
            costText = rec.cost.map { String(format: "%.2f", $0) } ?? ""
            shopName = rec.shopName
            notes = rec.notes
        } else {
            if let sched = linkedSchedule {
                title = sched.title
                category = sched.category
            }
            if vehicle.odometer > 0 {
                odometerText = String(vehicle.odometer)
            }
        }
    }

    private func save() {
        let parsedOdo = Int(odometerText.filter(\.isNumber))
        let parsedCost = Double(costText.replacingOccurrences(of: ",", with: "").trimmingCharacters(in: .whitespaces))

        if let existing = existingRecord {
            existing.date = date
            existing.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
            existing.category = category
            existing.odometer = parsedOdo
            existing.cost = parsedCost
            existing.shopName = shopName.trimmingCharacters(in: .whitespacesAndNewlines)
            existing.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        } else {
            let record = ServiceRecord(
                date: date,
                title: title.trimmingCharacters(in: .whitespacesAndNewlines),
                category: category,
                odometer: parsedOdo,
                cost: parsedCost,
                shopName: shopName.trimmingCharacters(in: .whitespacesAndNewlines),
                notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
                vehicle: vehicle
            )
            modelContext.insert(record)

            if let sched = linkedSchedule {
                sched.lastCompletedDate = date
                if let odo = parsedOdo {
                    sched.lastCompletedOdometer = odo
                }
            }

            if updateVehicleOdometer, let odo = parsedOdo, odo > vehicle.odometer {
                vehicle.odometer = odo
                vehicle.odometerUpdatedAt = Date()
            }
        }

        try? modelContext.save()
        onSaved()
        dismiss()
    }
}
