import CarsCore
import SwiftData
import SwiftUI

/// Adaptive root view: two-column NavigationSplitView on iPad (regular width),
/// and a native push NavigationStack on iPhone (compact width).
struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.scenePhase) private var scenePhase
    @Environment(NotificationManager.self) private var notifications

    @Query(sort: [SortDescriptor(\Vehicle.sortOrder), SortDescriptor(\Vehicle.createdAt)])
    private var vehicles: [Vehicle]

    let storageMode: StorageMode

    @State private var regularSelection: SidebarSelection = .overview
    @State private var compactPath: [SidebarSelection] = []
    @State private var columnVisibility: NavigationSplitViewVisibility = .all
    @State private var showAddVehicle = false
    @State private var showSettings = false

    var body: some View {
        Group {
            if sizeClass == .regular {
                NavigationSplitView(columnVisibility: $columnVisibility) {
                    GarageSidebarView(
                        vehicles: vehicles,
                        selected: regularSelection,
                        onSelect: { regularSelection = $0 },
                        onAddVehicle: { showAddVehicle = true },
                        onShowSettings: { showSettings = true },
                        onLoadSample: loadSampleGarage,
                        onDeleteVehicle: deleteVehicle
                    )
                    .navigationSplitViewColumnWidth(min: 300, ideal: 340, max: 400)
                } detail: {
                    NavigationStack {
                        destinationView(for: regularSelection)
                    }
                }
                .navigationSplitViewStyle(.balanced)
            } else {
                NavigationStack(path: $compactPath) {
                    GarageSidebarView(
                        vehicles: vehicles,
                        selected: nil,
                        onSelect: { compactPath.append($0) },
                        onAddVehicle: { showAddVehicle = true },
                        onShowSettings: { showSettings = true },
                        onLoadSample: loadSampleGarage,
                        onDeleteVehicle: deleteVehicle
                    )
                    .navigationDestination(for: SidebarSelection.self) { dest in
                        destinationView(for: dest)
                    }
                }
            }
        }
        .background(Theme.ground)
        .foregroundStyle(Theme.cream)
        .tint(Theme.gold)
        .sheet(isPresented: $showAddVehicle) {
            VehicleEditorSheet(vehicle: nil, existingCount: vehicles.count, onSaved: refreshReminders)
        }
        .sheet(isPresented: $showSettings) {
            SettingsView(
                vehicles: vehicles,
                storageMode: storageMode,
                onDataChanged: refreshReminders
            )
        }
        .onAppear {
            refreshReminders()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                refreshReminders()
            }
        }
        .onChange(of: vehicles.count) { _, _ in
            pruneDeletedSelections()
            refreshReminders()
        }
    }

    @ViewBuilder
    private func destinationView(for dest: SidebarSelection) -> some View {
        switch dest {
        case .vehicle(let id):
            if let vehicle = vehicles.first(where: { $0.id == id }) {
                VehicleDetailView(
                    vehicle: vehicle,
                    onDataChanged: refreshReminders,
                    onDeleteVehicle: deleteVehicle
                )
            } else {
                fleetOverview
            }
        case .overview:
            fleetOverview
        }
    }

    private var fleetOverview: some View {
        FleetOverviewView(
            vehicles: vehicles,
            onSelectVehicle: { id in
                if sizeClass == .regular {
                    regularSelection = .vehicle(id)
                } else {
                    compactPath.append(.vehicle(id))
                }
            },
            onAddVehicle: { showAddVehicle = true },
            onLoadSample: loadSampleGarage
        )
    }

    private func loadSampleGarage() {
        SampleDataLoader.loadSampleGarage(into: modelContext, existingVehicles: vehicles)
        refreshReminders()
    }

    private func deleteVehicle(_ vehicle: Vehicle) {
        let deletedID = vehicle.id
        if regularSelection == .vehicle(deletedID) {
            regularSelection = .overview
        }
        compactPath.removeAll { $0 == .vehicle(deletedID) }
        modelContext.delete(vehicle)
        try? modelContext.save()
        refreshReminders()
    }

    private func pruneDeletedSelections() {
        let validIDs = Set(vehicles.map(\.id))
        if case .vehicle(let id) = regularSelection, !validIDs.contains(id) {
            regularSelection = .overview
        }
        compactPath.removeAll { item in
            if case .vehicle(let id) = item { return !validIDs.contains(id) }
            return false
        }
    }

    private func refreshReminders() {
        let snaps = vehicles.map { $0.snapshot() }
        Task {
            await notifications.refresh(vehicles: snaps)
        }
    }
}
