import CarsCore
import SwiftData
import SwiftUI

/// Add or edit a vehicle's complete profile, registration, insurance, and specs.
struct VehicleEditorSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let existingVehicle: Vehicle?
    var existingCount: Int = 0
    var onSaved: () -> Void

    @State private var nickname = ""
    @State private var yearText = String(Calendar.current.component(.year, from: Date()))
    @State private var make = ""
    @State private var model = ""
    @State private var trim = ""
    @State private var exteriorColor = ""
    @State private var accentID = "gold"
    @State private var driverName = ""
    @State private var vin = ""
    @State private var odometerText = ""

    @State private var licensePlate = ""
    @State private var plateState = ""
    @State private var hasPlateExpiration = false
    @State private var plateExpiration = Calendar.current.date(byAdding: .year, value: 1, to: Date()) ?? Date()
    @State private var hasInspectionExpiration = false
    @State private var inspectionExpiration = Calendar.current.date(byAdding: .year, value: 1, to: Date()) ?? Date()

    @State private var insuranceCarrier = ""
    @State private var insurancePolicyNumber = ""
    @State private var hasInsuranceExpiration = false
    @State private var insuranceExpiration = Calendar.current.date(byAdding: .month, value: 6, to: Date()) ?? Date()
    @State private var insuranceAgentName = ""
    @State private var insuranceAgentPhone = ""
    @State private var roadsidePhone = ""
    @State private var insuranceNotes = ""

    @State private var tireSize = ""
    @State private var oilType = ""
    @State private var fuelType = ""
    @State private var hasPurchaseDate = false
    @State private var purchaseDate = Date()
    @State private var purchasePriceText = ""
    @State private var notes = ""

    @State private var addStarterSchedules = true

    init(vehicle: Vehicle?, existingCount: Int = 0, onSaved: @escaping () -> Void) {
        self.existingVehicle = vehicle
        self.existingCount = existingCount
        self.onSaved = onSaved
    }

    private var vinValidation: VinValidationResult {
        VinValidator.validate(vin)
    }

    private var canSave: Bool {
        let hasName = !make.trimmingCharacters(in: .whitespaces).isEmpty
            || !model.trimmingCharacters(in: .whitespaces).isEmpty
            || !nickname.trimmingCharacters(in: .whitespaces).isEmpty
        return hasName && vinValidation.isAcceptable
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Vehicle") {
                    TextField("Nickname (optional, e.g. Trail Wagon)", text: $nickname)
                    HStack {
                        TextField("Year", text: $yearText)
                            .keyboardType(.numberPad)
                            .frame(width: 72)
                        Divider()
                        TextField("Make (e.g. Subaru)", text: $make)
                    }
                    TextField("Model (e.g. Outback)", text: $model)
                    TextField("Trim (optional)", text: $trim)
                    TextField("Exterior Color", text: $exteriorColor)
                    TextField("Primary Driver", text: $driverName)

                    HStack {
                        Text("Badge Color")
                            .foregroundStyle(Theme.muted)
                        Spacer()
                        HStack(spacing: 10) {
                            ForEach(Theme.vehicleAccents, id: \.id) { item in
                                Button {
                                    accentID = item.id
                                } label: {
                                    Circle()
                                        .fill(item.color)
                                        .frame(width: 24, height: 24)
                                        .overlay(
                                            Circle()
                                                .stroke(Theme.cream, lineWidth: accentID == item.id ? 2.5 : 0)
                                                .padding(-2)
                                        )
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(item.name)
                            }
                        }
                    }
                }
                .listRowBackground(Theme.panel)

                Section {
                    TextField("17-character VIN", text: $vin)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .font(.body.monospaced())
                    if let message = vinValidation.message {
                        Label(
                            message,
                            systemImage: vinValidation == .valid ? "checkmark.circle.fill" : "exclamationmark.triangle.fill"
                        )
                        .font(.caption)
                        .foregroundStyle(
                            vinValidation == .valid ? Theme.ok : (vinValidation.isAcceptable ? Theme.gold : Theme.overdue)
                        )
                    }
                    HStack {
                        Text("Odometer (miles)")
                        Spacer()
                        TextField("0", text: $odometerText)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .monospacedDigit()
                    }
                } header: {
                    Text("VIN & Mileage")
                }
                .listRowBackground(Theme.panel)

                Section("Registration & Plates") {
                    HStack {
                        TextField("State (e.g. AZ)", text: $plateState)
                            .textInputAutocapitalization(.characters)
                            .autocorrectionDisabled()
                            .frame(width: 90)
                        Divider()
                        TextField("License Plate", text: $licensePlate)
                            .textInputAutocapitalization(.characters)
                            .autocorrectionDisabled()
                            .font(.body.monospaced())
                    }

                    Toggle("Track Plate Expiration", isOn: $hasPlateExpiration)
                    if hasPlateExpiration {
                        DatePicker("Plate Expires", selection: $plateExpiration, displayedComponents: .date)
                    }

                    Toggle("Track Inspection / Emissions", isOn: $hasInspectionExpiration)
                    if hasInspectionExpiration {
                        DatePicker("Inspection Expires", selection: $inspectionExpiration, displayedComponents: .date)
                    }
                }
                .listRowBackground(Theme.panel)

                Section("Insurance") {
                    TextField("Insurance Carrier (e.g. USAA)", text: $insuranceCarrier)
                    TextField("Policy Number", text: $insurancePolicyNumber)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .font(.body.monospaced())

                    Toggle("Track Policy Renewal", isOn: $hasInsuranceExpiration)
                    if hasInsuranceExpiration {
                        DatePicker("Policy Renews", selection: $insuranceExpiration, displayedComponents: .date)
                    }

                    TextField("Agent / Office Name", text: $insuranceAgentName)
                    TextField("Agent Phone", text: $insuranceAgentPhone)
                        .keyboardType(.phonePad)
                    TextField("Roadside Assistance Phone", text: $roadsidePhone)
                        .keyboardType(.phonePad)
                    TextField("Coverage Notes (deductibles, glass, etc.)", text: $insuranceNotes, axis: .vertical)
                        .lineLimit(2...4)
                }
                .listRowBackground(Theme.panel)

                Section("Specs & Notes") {
                    TextField("Tire Size (e.g. 225/65R17)", text: $tireSize)
                        .autocorrectionDisabled()
                    TextField("Oil Weight / Type (e.g. 0W-20 Synthetic)", text: $oilType)
                    TextField("Fuel Type (e.g. 87 Regular)", text: $fuelType)

                    Toggle("Track Purchase Date", isOn: $hasPurchaseDate)
                    if hasPurchaseDate {
                        DatePicker("Purchased", selection: $purchaseDate, displayedComponents: .date)
                    }

                    HStack {
                        Text("Purchase Price ($)")
                        Spacer()
                        TextField("Optional", text: $purchasePriceText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .monospacedDigit()
                    }

                    TextField("General Notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
                .listRowBackground(Theme.panel)

                if existingVehicle == nil {
                    Section {
                        Toggle("Add starter maintenance schedule", isOn: $addStarterSchedules)
                    } footer: {
                        Text("Creates Oil Change, Tire Rotation, Air Filters, and Wiper Blades schedules that you can customize anytime.")
                    }
                    .listRowBackground(Theme.panel)
                }
            }
            .nightGround()
            .navigationTitle(existingVehicle == nil ? "Add Vehicle" : "Edit Vehicle")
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

    private func loadExisting() {
        guard let v = existingVehicle else {
            let accents = Theme.vehicleAccents.map(\.id)
            accentID = accents[existingCount % accents.count]
            return
        }
        nickname = v.nickname
        yearText = v.year > 0 ? String(v.year) : ""
        make = v.make
        model = v.model
        trim = v.trim
        exteriorColor = v.exteriorColor
        accentID = v.accentID
        driverName = v.driverName
        vin = v.vin
        odometerText = v.odometer > 0 ? String(v.odometer) : ""

        licensePlate = v.licensePlate
        plateState = v.plateState
        if let exp = v.plateExpiration {
            hasPlateExpiration = true
            plateExpiration = exp
        }
        if let exp = v.inspectionExpiration {
            hasInspectionExpiration = true
            inspectionExpiration = exp
        }

        insuranceCarrier = v.insuranceCarrier
        insurancePolicyNumber = v.insurancePolicyNumber
        if let exp = v.insuranceExpiration {
            hasInsuranceExpiration = true
            insuranceExpiration = exp
        }
        insuranceAgentName = v.insuranceAgentName
        insuranceAgentPhone = v.insuranceAgentPhone
        roadsidePhone = v.roadsidePhone
        insuranceNotes = v.insuranceNotes

        tireSize = v.tireSize
        oilType = v.oilType
        fuelType = v.fuelType
        if let pd = v.purchaseDate {
            hasPurchaseDate = true
            purchaseDate = pd
        }
        if let price = v.purchasePrice {
            purchasePriceText = String(format: "%.2f", price)
        }
        notes = v.notes
    }

    private func save() {
        let parsedYear = Int(yearText.filter(\.isNumber)) ?? Calendar.current.component(.year, from: Date())
        let parsedOdometer = Int(odometerText.filter(\.isNumber)) ?? 0
        let parsedPrice = Double(purchasePriceText.replacingOccurrences(of: ",", with: "").trimmingCharacters(in: .whitespaces))
        let normalizedVIN = VinValidator.normalize(vin)
        let normalizedPlate = CarsFormat.normalizedPlate(licensePlate)
        let normalizedState = plateState.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()

        let target: Vehicle
        if let existing = existingVehicle {
            target = existing
            if parsedOdometer != existing.odometer {
                target.odometerUpdatedAt = Date()
            }
        } else {
            target = Vehicle(sortOrder: existingCount)
            target.odometerUpdatedAt = parsedOdometer > 0 ? Date() : nil
            modelContext.insert(target)
        }

        target.nickname = nickname.trimmingCharacters(in: .whitespacesAndNewlines)
        target.year = parsedYear
        target.make = make.trimmingCharacters(in: .whitespacesAndNewlines)
        target.model = model.trimmingCharacters(in: .whitespacesAndNewlines)
        target.trim = trim.trimmingCharacters(in: .whitespacesAndNewlines)
        target.exteriorColor = exteriorColor.trimmingCharacters(in: .whitespacesAndNewlines)
        target.accentID = accentID
        target.driverName = driverName.trimmingCharacters(in: .whitespacesAndNewlines)
        target.vin = normalizedVIN
        target.odometer = parsedOdometer

        target.licensePlate = normalizedPlate
        target.plateState = normalizedState
        target.plateExpiration = hasPlateExpiration ? plateExpiration : nil
        target.inspectionExpiration = hasInspectionExpiration ? inspectionExpiration : nil

        target.insuranceCarrier = insuranceCarrier.trimmingCharacters(in: .whitespacesAndNewlines)
        target.insurancePolicyNumber = insurancePolicyNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        target.insuranceExpiration = hasInsuranceExpiration ? insuranceExpiration : nil
        target.insuranceAgentName = insuranceAgentName.trimmingCharacters(in: .whitespacesAndNewlines)
        target.insuranceAgentPhone = insuranceAgentPhone.trimmingCharacters(in: .whitespacesAndNewlines)
        target.roadsidePhone = roadsidePhone.trimmingCharacters(in: .whitespacesAndNewlines)
        target.insuranceNotes = insuranceNotes.trimmingCharacters(in: .whitespacesAndNewlines)

        target.tireSize = tireSize.trimmingCharacters(in: .whitespacesAndNewlines)
        target.oilType = oilType.trimmingCharacters(in: .whitespacesAndNewlines)
        target.fuelType = fuelType.trimmingCharacters(in: .whitespacesAndNewlines)
        target.purchaseDate = hasPurchaseDate ? purchaseDate : nil
        target.purchasePrice = parsedPrice
        target.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)

        if existingVehicle == nil && addStarterSchedules {
            for preset in MaintenancePresets.starterBundle {
                let schedule = MaintenanceSchedule(
                    title: preset.title,
                    category: preset.category,
                    intervalMiles: preset.intervalMiles,
                    intervalMonths: preset.intervalMonths,
                    notes: preset.notes,
                    vehicle: target
                )
                modelContext.insert(schedule)
            }
        }

        try? modelContext.save()
        onSaved()
        dismiss()
    }
}
