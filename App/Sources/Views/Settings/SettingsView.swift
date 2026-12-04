import CarsCore
import SwiftData
import SwiftUI
import UniformTypeIdentifiers

/// App settings: notifications, iCloud sync status, JSON backup/restore, and sample data loader.
struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(NotificationManager.self) private var notifications

    let vehicles: [Vehicle]
    let storageMode: StorageMode
    var onDataChanged: () -> Void

    @State private var includeAttachmentsInExport = true
    @State private var exportDocument: GarageBackupDocument?
    @State private var showExporter = false
    @State private var showImporter = false
    @State private var statusBanner: String?

    private var hasSampleVehicles: Bool {
        vehicles.contains(where: \.isSample)
    }

    private var snapshots: [VehicleSnapshot] {
        vehicles.map { $0.snapshot() }
    }

    var body: some View {
        NavigationStack {
            Form {
                remindersSection
                syncSection
                backupSection
                sampleDataSection
                aboutSection
            }
            .nightGround()
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .bold()
                }
            }
            .fileExporter(
                isPresented: $showExporter,
                document: exportDocument,
                contentType: .json,
                defaultFilename: exportFilename()
            ) { result in
                switch result {
                case .success:
                    statusBanner = "Exported JSON backup of \(vehicles.count) vehicle\(vehicles.count == 1 ? "" : "s")."
                case .failure(let error):
                    statusBanner = "Export failed: \(error.localizedDescription)"
                }
            }
            .fileImporter(
                isPresented: $showImporter,
                allowedContentTypes: [.json],
                allowsMultipleSelection: false
            ) { result in
                handleImport(result)
            }
            .alert("Backup", isPresented: Binding(
                get: { statusBanner != nil },
                set: { if !$0 { statusBanner = nil } }
            )) {
                Button("OK") { statusBanner = nil }
            } message: {
                Text(statusBanner ?? "")
            }
        }
        .preferredColorScheme(.dark)
        .tint(Theme.gold)
    }

    private var remindersSection: some View {
        @Bindable var mgr = notifications
        return Section {
            Toggle(
                "Enable Reminders",
                isOn: Binding(
                    get: { mgr.preferences.enabled },
                    set: { on in Task { await mgr.setEnabled(on, vehicles: snapshots) } }
                )
            )

            if mgr.preferences.enabled {
                Toggle("Plate & Registration", isOn: $mgr.preferences.includeRegistration)
                Toggle("Inspection / Emissions", isOn: $mgr.preferences.includeInspection)
                Toggle("Insurance Renewals", isOn: $mgr.preferences.includeInsurance)
                Toggle("Time-Based Maintenance", isOn: $mgr.preferences.includeMaintenance)

                Picker("Reminder Time", selection: $mgr.preferences.notifyHour) {
                    ForEach([7, 8, 9, 10, 12, 17, 19], id: \.self) { hour in
                        Text(formatHour(hour)).tag(hour)
                    }
                }
            }

            if mgr.blocked {
                SettingsNote("Notifications are off for Cars, so expiration and maintenance reminders cannot fire.")
            }

            if mgr.preferences.enabled && !mgr.blocked {
                Text("\(mgr.scheduledCount) upcoming reminder\(mgr.scheduledCount == 1 ? "" : "s") scheduled (30 days, 7 days, and day-of). Refreshed automatically when you open Cars.")
                    .font(.caption)
                    .foregroundStyle(Theme.muted)
            }
        } header: {
            Text("Reminders")
        } footer: {
            Text("Local notifications alert you ahead of plate expirations, insurance renewals, and maintenance due dates.")
        }
        .listRowBackground(Theme.panel)
        .onChange(of: mgr.preferences) { _, _ in
            Task { await mgr.refresh(vehicles: snapshots) }
        }
    }

    private var syncSection: some View {
        Section("iCloud & Storage") {
            HStack(spacing: 12) {
                Image(systemName: storageMode == .iCloud(containerID: ModelContainerFactory.cloudKitContainerID) ? "icloud.fill" : "internaldrive.fill")
                    .font(.title3)
                    .foregroundStyle(Theme.sky)
                VStack(alignment: .leading, spacing: 2) {
                    Text(storageMode.title)
                        .font(.subheadline.bold())
                        .foregroundStyle(Theme.cream)
                    Text(storageMode.detail)
                        .font(.caption)
                        .foregroundStyle(Theme.muted)
                }
            }
            .padding(.vertical, 2)
        }
        .listRowBackground(Theme.panel)
    }

    private var backupSection: some View {
        Section {
            Toggle("Include Photos & PDFs in Backup", isOn: $includeAttachmentsInExport)

            Button {
                do {
                    let data = try BackupService.exportBackup(
                        vehicles: vehicles,
                        includeAttachments: includeAttachmentsInExport
                    )
                    exportDocument = GarageBackupDocument(data: data)
                    showExporter = true
                } catch {
                    statusBanner = "Could not create backup: \(error.localizedDescription)"
                }
            } label: {
                Label("Export Garage JSON Backup", systemImage: "square.and.arrow.up")
            }
            .disabled(vehicles.isEmpty)

            Button {
                showImporter = true
            } label: {
                Label("Import Garage JSON Backup", systemImage: "square.and.arrow.down")
            }
        } header: {
            Text("JSON Backup & Portability")
        } footer: {
            Text("Export a human-readable JSON snapshot of all vehicles, schedules, service records, and optional attachments.")
        }
        .listRowBackground(Theme.panel)
    }

    private var sampleDataSection: some View {
        Section {
            if hasSampleVehicles {
                Button(role: .destructive) {
                    SampleDataLoader.removeSampleGarage(from: modelContext, existingVehicles: vehicles)
                    onDataChanged()
                } label: {
                    Label("Remove Sample Vehicles", systemImage: "trash")
                }
            } else {
                Button {
                    SampleDataLoader.loadSampleGarage(into: modelContext, existingVehicles: vehicles)
                    onDataChanged()
                } label: {
                    Label("Load 4 Sample Vehicles", systemImage: "sparkles")
                }
            }
        } header: {
            Text("Sample Garage")
        } footer: {
            Text("Loads 4 realistic demo vehicles (with overdue, due-soon, and up-to-date states) tagged as Sample so you can remove them cleanly without touching your own cars.")
        }
        .listRowBackground(Theme.panel)
    }

    private var aboutSection: some View {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.1.0"
        return Section("About") {
            HStack {
                Text("Cars")
                    .foregroundStyle(Theme.cream)
                Spacer()
                Text("v\(version)")
                    .monospacedDigit()
                    .foregroundStyle(Theme.muted)
            }
        }
        .listRowBackground(Theme.panel)
    }

    private func exportFilename() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return "cars-garage-\(formatter.string(from: Date()))"
    }

    private func formatHour(_ hour: Int) -> String {
        let h = hour % 12 == 0 ? 12 : hour % 12
        let suffix = hour < 12 ? "AM" : "PM"
        return "\(h):00 \(suffix)"
    }

    private func handleImport(_ result: Result<[URL], Error>) {
        switch result {
        case .failure(let error):
            statusBanner = "Import cancelled or failed: \(error.localizedDescription)"
        case .success(let urls):
            guard let url = urls.first else { return }
            let accessed = url.startAccessingSecurityScopedResource()
            defer { if accessed { url.stopAccessingSecurityScopedResource() } }
            do {
                let data = try Data(contentsOf: url)
                let summary = try BackupService.importBackup(
                    data: data,
                    into: modelContext,
                    existingVehicles: vehicles
                )
                onDataChanged()
                if summary.skippedExisting > 0 {
                    statusBanner = "Imported \(summary.addedVehicles) vehicle(s). Skipped \(summary.skippedExisting) already in your garage."
                } else {
                    statusBanner = "Imported \(summary.addedVehicles) vehicle(s) into your garage."
                }
            } catch {
                statusBanner = "Could not read backup file: \(error.localizedDescription)"
            }
        }
    }
}
