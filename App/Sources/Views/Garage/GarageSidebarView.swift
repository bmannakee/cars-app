import CarsCore
import SwiftUI

enum SidebarSelection: Hashable {
    case overview
    case vehicle(UUID)
}

/// Primary sidebar on iPad and root Garage home screen on iPhone.
struct GarageSidebarView: View {
    let vehicles: [Vehicle]
    var selected: SidebarSelection?
    var onSelect: (SidebarSelection) -> Void
    var onAddVehicle: () -> Void
    var onShowSettings: () -> Void
    var onLoadSample: () -> Void
    var onDeleteVehicle: (Vehicle) -> Void

    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var vehiclePendingDelete: Vehicle?

    private var attentionItems: [AttentionItem] {
        AttentionEngine.evaluate(vehicles: vehicles.map { $0.snapshot() })
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if vehicles.isEmpty {
                    emptyStateCard
                } else {
                    fleetAttentionCard
                    vehiclesListSection
                }
            }
            .padding()
        }
        .background(Theme.ground)
        .navigationTitle("Cars")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    onShowSettings()
                } label: {
                    Image(systemName: "gearshape")
                        .foregroundStyle(Theme.muted)
                }
                .accessibilityLabel("Settings")
            }

            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    onAddVehicle()
                } label: {
                    Image(systemName: "plus")
                        .fontWeight(.semibold)
                        .foregroundStyle(Theme.gold)
                }
                .accessibilityLabel("Add Vehicle")
            }
        }
        .confirmationDialog(
            "Delete \(vehiclePendingDelete?.displayName ?? "Vehicle")?",
            isPresented: Binding(
                get: { vehiclePendingDelete != nil },
                set: { if !$0 { vehiclePendingDelete = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Delete Vehicle", role: .destructive) {
                if let vehicle = vehiclePendingDelete {
                    onDeleteVehicle(vehicle)
                }
                vehiclePendingDelete = nil
            }
            Button("Cancel", role: .cancel) {
                vehiclePendingDelete = nil
            }
        } message: {
            Text("This removes the vehicle, its maintenance schedules, service log, and attached documents from iCloud.")
        }
    }

    private var emptyStateCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: "car.2.fill")
                    .font(.title2)
                    .foregroundStyle(Theme.gold)
                VStack(alignment: .leading, spacing: 2) {
                    Text("No Vehicles Yet")
                        .font(.headline)
                        .foregroundStyle(Theme.cream)
                    Text("Add your cars to track plates, insurance, VINs, and maintenance.")
                        .font(.caption)
                        .foregroundStyle(Theme.muted)
                }
            }

            Button {
                onAddVehicle()
            } label: {
                Label("Add Vehicle", systemImage: "plus")
                    .font(.subheadline.bold())
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
            }
            .buttonStyle(.borderedProminent)
            .tint(Theme.gold)
            .foregroundStyle(Color.black)

            Button {
                onLoadSample()
            } label: {
                Label("Load 4 Sample Vehicles", systemImage: "sparkles")
                    .font(.caption.bold())
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 4)
            }
            .buttonStyle(.bordered)
            .tint(Theme.sky)
        }
        .padding(16)
        .nightCard()
    }

    private var fleetAttentionCard: some View {
        let overdue = attentionItems.filter { $0.urgency == .overdue }.count
        let dueSoon = attentionItems.filter { $0.urgency == .dueSoon }.count
        let isSelected = selected == .overview && sizeClass == .regular

        let highlightColor: Color = overdue > 0 ? Theme.overdue : (dueSoon > 0 ? Theme.gold : Theme.ok)
        let headline: String = {
            if overdue > 0 {
                return "\(overdue) overdue · \(dueSoon) due soon"
            } else if dueSoon > 0 {
                return "\(dueSoon) upcoming item\(dueSoon == 1 ? "" : "s")"
            } else {
                return "All \(vehicles.count) vehicle\(vehicles.count == 1 ? "" : "s") looking good"
            }
        }()

        return VStack(alignment: .leading, spacing: 6) {
            SectionLabel("Fleet Summary", color: overdue > 0 ? Theme.overdue : Theme.gold)

            Button {
                onSelect(.overview)
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: overdue > 0 ? "exclamationmark.triangle.fill" : (dueSoon > 0 ? "clock.badge.exclamationmark.fill" : "checkmark.seal.fill"))
                        .font(.title3)
                        .foregroundStyle(highlightColor)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(headline)
                            .font(.subheadline.bold())
                            .monospacedDigit()
                            .foregroundStyle(Theme.cream)
                        if let first = attentionItems.first {
                            Text("\(first.vehicleName): \(first.title) — \(first.detail)")
                                .font(.caption)
                                .foregroundStyle(Theme.muted)
                                .lineLimit(2)
                        } else {
                            Text("Plates, insurance & maintenance are up to date")
                                .font(.caption)
                                .foregroundStyle(Theme.muted)
                        }
                    }

                    Spacer(minLength: 4)

                    Image(systemName: "chevron.right")
                        .font(.caption.bold())
                        .foregroundStyle(isSelected ? Theme.sky : Theme.muted)
                }
                .padding(12)
                .nightCard(
                    highlighted: isSelected || overdue > 0,
                    accent: isSelected ? Theme.sky : highlightColor
                )
            }
            .buttonStyle(.plain)
        }
    }

    private var vehiclesListSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                SectionLabel("Vehicles (\(vehicles.count))")
                Spacer()
            }

            VStack(spacing: 10) {
                ForEach(vehicles) { vehicle in
                    let isSelected = selected == .vehicle(vehicle.id) && sizeClass == .regular
                    Button {
                        onSelect(.vehicle(vehicle.id))
                    } label: {
                        VehicleCard(vehicle: vehicle, isSelected: isSelected)
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button(role: .destructive) {
                            vehiclePendingDelete = vehicle
                        } label: {
                            Label("Delete Vehicle", systemImage: "trash")
                        }
                    }
                }
            }
        }
    }
}
