import CarsCore
import SwiftUI

/// Nightpass-style vehicle card used in the Garage list and Fleet Overview.
struct VehicleCard: View {
    let vehicle: Vehicle
    var isSelected: Bool = false

    private var urgency: UrgencyLevel {
        AttentionEngine.vehicleUrgency(vehicle.snapshot())
    }

    private var accent: Color {
        Theme.accentColor(id: vehicle.accentID)
    }

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(accent)
                .frame(width: 4)
                .padding(.vertical, 2)

            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top, spacing: 8) {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Text(vehicle.displayName)
                                .font(.headline)
                                .foregroundStyle(Theme.cream)
                                .lineLimit(1)
                            if vehicle.isSample {
                                Text("SAMPLE")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundStyle(Theme.sky)
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 2)
                                    .background(Theme.sky.opacity(0.16), in: Capsule())
                            }
                        }

                        if !vehicle.secondaryTitle.isEmpty {
                            Text(vehicle.secondaryTitle)
                                .font(.caption)
                                .foregroundStyle(Theme.muted)
                                .lineLimit(1)
                        }
                    }

                    Spacer(minLength: 4)

                    UrgencyBadge(urgency: urgency, compact: urgency == .ok)
                }

                HStack(spacing: 10) {
                    if !vehicle.driverName.isEmpty {
                        Label(vehicle.driverName, systemImage: "person.fill")
                            .font(.caption)
                            .foregroundStyle(Theme.cream.opacity(0.85))
                            .lineLimit(1)
                    }

                    if !vehicle.licensePlate.isEmpty {
                        PlateChip(plate: vehicle.licensePlate, state: vehicle.plateState)
                    }

                    Spacer(minLength: 4)

                    Text(CarsFormat.odometer(vehicle.odometer))
                        .font(.caption.bold())
                        .monospacedDigit()
                        .foregroundStyle(Theme.muted)
                }
            }
        }
        .padding(12)
        .nightCard(highlighted: isSelected, accent: Theme.sky)
        .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
