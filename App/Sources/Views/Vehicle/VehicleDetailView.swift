import CarsCore
import SwiftUI

enum VehicleTab: String, CaseIterable, Identifiable {
    case overview = "Overview"
    case maintenance = "Maintenance"
    case history = "History"
    case documents = "Docs"

    var id: String { rawValue }
}

/// Full dashboard for a single vehicle, with Nightpass-style segmented tab switching.
struct VehicleDetailView: View {
    let vehicle: Vehicle
    var onDataChanged: () -> Void
    var onDeleteVehicle: (Vehicle) -> Void

    @State private var selectedTab: VehicleTab = .overview
    @State private var showEditSheet = false
    @State private var showOdometerSheet = false
    @State private var showLogServiceSheet = false
    @State private var showDeleteConfirm = false
    @State private var viewingDocument: VehicleDocument?

    private var urgency: UrgencyLevel {
        AttentionEngine.vehicleUrgency(vehicle.snapshot())
    }

    private var accent: Color {
        Theme.accentColor(id: vehicle.accentID)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                headerCard

                Picker("Section", selection: $selectedTab) {
                    ForEach(VehicleTab.allCases) { tab in
                        Text(tab.rawValue).tag(tab)
                    }
                }
                .pickerStyle(.segmented)

                switch selectedTab {
                case .overview:
                    VehicleOverviewTab(
                        vehicle: vehicle,
                        onUpdateOdometer: { showOdometerSheet = true },
                        onOpenMaintenance: { selectedTab = .maintenance },
                        onOpenDocument: { viewingDocument = $0 }
                    )
                case .maintenance:
                    MaintenanceTabView(
                        vehicle: vehicle,
                        onDataChanged: onDataChanged
                    )
                case .history:
                    ServiceHistoryTabView(
                        vehicle: vehicle,
                        onDataChanged: onDataChanged
                    )
                case .documents:
                    DocumentsTabView(
                        vehicle: vehicle,
                        onOpenDocument: { viewingDocument = $0 }
                    )
                }
            }
            .padding()
            .frame(maxWidth: 1000, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.ground)
        .navigationTitle(vehicle.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {
                    showLogServiceSheet = true
                } label: {
                    Image(systemName: "wrench.and.screwdriver")
                        .foregroundStyle(Theme.gold)
                }
                .accessibilityLabel("Log Service")

                Menu {
                    Button {
                        showEditSheet = true
                    } label: {
                        Label("Edit Vehicle", systemImage: "pencil")
                    }

                    Button {
                        showOdometerSheet = true
                    } label: {
                        Label("Update Odometer", systemImage: "gauge.with.dots.needle.67percent")
                    }

                    Divider()

                    Button(role: .destructive) {
                        showDeleteConfirm = true
                    } label: {
                        Label("Delete Vehicle", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .foregroundStyle(Theme.cream)
                }
                .accessibilityLabel("Vehicle Actions")
            }
        }
        .sheet(isPresented: $showEditSheet) {
            VehicleEditorSheet(vehicle: vehicle, onSaved: onDataChanged)
        }
        .sheet(isPresented: $showOdometerSheet) {
            OdometerUpdateSheet(vehicle: vehicle, onSaved: onDataChanged)
        }
        .sheet(isPresented: $showLogServiceSheet) {
            LogServiceSheet(vehicle: vehicle, schedule: nil, onSaved: onDataChanged)
        }
        .sheet(item: $viewingDocument) { doc in
            DocumentViewerSheet(document: doc)
        }
        .confirmationDialog(
            "Delete \(vehicle.displayName)?",
            isPresented: $showDeleteConfirm,
            titleVisibility: .visible
        ) {
            Button("Delete Vehicle", role: .destructive) {
                onDeleteVehicle(vehicle)
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This removes the vehicle, all maintenance schedules, service logs, and documents.")
        }
    }

    private var headerCard: some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(accent)
                .frame(width: 5)

            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top, spacing: 8) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(vehicle.displayName)
                            .font(.title2.bold())
                            .foregroundStyle(Theme.cream)
                        if !vehicle.secondaryTitle.isEmpty {
                            Text(vehicle.secondaryTitle)
                                .font(.subheadline)
                                .foregroundStyle(Theme.muted)
                        }
                    }
                    Spacer()
                    UrgencyBadge(urgency: urgency)
                }

                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 12) {
                        headerMetaItems
                        Spacer(minLength: 8)
                        odometerButton
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 12) { headerMetaItems }
                        odometerButton
                    }
                }
            }
        }
        .padding(14)
        .nightCard()
    }

    @ViewBuilder
    private var headerMetaItems: some View {
        if !vehicle.driverName.isEmpty {
            Label(vehicle.driverName, systemImage: "person.fill")
                .font(.caption.weight(.medium))
                .foregroundStyle(Theme.cream)
        }

        if !vehicle.licensePlate.isEmpty {
            PlateChip(plate: vehicle.licensePlate, state: vehicle.plateState)
        }

        if !vehicle.exteriorColor.isEmpty {
            Text(vehicle.exteriorColor)
                .font(.caption)
                .foregroundStyle(Theme.muted)
        }
    }

    private var odometerButton: some View {
        Button {
            showOdometerSheet = true
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "gauge.with.dots.needle.67percent")
                    .font(.caption)
                    .foregroundStyle(Theme.gold)
                Text(CarsFormat.odometer(vehicle.odometer))
                    .font(.subheadline.bold())
                    .monospacedDigit()
                    .foregroundStyle(Theme.cream)
                Image(systemName: "pencil")
                    .font(.caption2)
                    .foregroundStyle(Theme.sky)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Theme.ground, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(Theme.line, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Odometer \(CarsFormat.odometer(vehicle.odometer)). Tap to update.")
    }
}
