import CarsCore
import SwiftData
import SwiftUI

/// Quick modal for updating a vehicle's current odometer reading.
struct OdometerUpdateSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let vehicle: Vehicle
    var onSaved: () -> Void

    @State private var odometerText = ""
    @FocusState private var isFocused: Bool

    private var parsedValue: Int? {
        Int(odometerText.filter(\.isNumber))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Text("Current Miles")
                            .foregroundStyle(Theme.muted)
                        Spacer()
                        TextField("0", text: $odometerText)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .font(.title3.bold())
                            .monospacedDigit()
                            .focused($isFocused)
                    }

                    HStack(spacing: 8) {
                        ForEach([100, 500, 1_000], id: \.self) { delta in
                            Button("+\(CarsFormat.number(delta))") {
                                let base = parsedValue ?? vehicle.odometer
                                odometerText = String(base + delta)
                            }
                            .buttonStyle(.bordered)
                            .tint(Theme.sky)
                            .font(.caption.bold())
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .trailing)
                } header: {
                    Text(vehicle.displayName)
                } footer: {
                    if let updated = vehicle.odometerUpdatedAt {
                        Text("Last recorded: \(CarsFormat.odometer(vehicle.odometer)) on \(CarsFormat.shortDate(updated)).")
                    }
                }
                .listRowBackground(Theme.panel)
            }
            .nightGround()
            .navigationTitle("Update Odometer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if let miles = parsedValue {
                            vehicle.odometer = miles
                            vehicle.odometerUpdatedAt = Date()
                            try? modelContext.save()
                            onSaved()
                        }
                        dismiss()
                    }
                    .bold()
                    .disabled(parsedValue == nil)
                }
            }
            .onAppear {
                odometerText = vehicle.odometer > 0 ? String(vehicle.odometer) : ""
                isFocused = true
            }
        }
        .presentationDetents([.medium])
        .preferredColorScheme(.dark)
        .tint(Theme.gold)
    }
}
