import CarsCore
import SwiftData
import SwiftUI

/// Chronological service history log with lifetime and current-year spend summaries.
struct ServiceHistoryTabView: View {
    @Environment(\.modelContext) private var modelContext

    let vehicle: Vehicle
    var onDataChanged: () -> Void

    @State private var showLogSheet = false
    @State private var editingRecord: ServiceRecord?

    private var records: [ServiceRecord] {
        vehicle.safeServiceRecords
    }

    private var currentYearSpend: Double {
        let year = Calendar.current.component(.year, from: Date())
        return records
            .filter { Calendar.current.component(.year, from: $0.date) == year }
            .compactMap(\.cost)
            .reduce(0, +)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            summaryBar

            HStack {
                SectionLabel("Service Log (\(records.count))")
                Spacer()
                Button {
                    showLogSheet = true
                } label: {
                    Label("Log Service", systemImage: "plus")
                        .font(.caption.bold())
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.gold)
                .foregroundStyle(Color.black)
            }

            if records.isEmpty {
                emptyCard
            } else {
                VStack(spacing: 10) {
                    ForEach(records) { record in
                        recordCard(record)
                    }
                }
            }
        }
        .sheet(isPresented: $showLogSheet) {
            LogServiceSheet(vehicle: vehicle, schedule: nil, onSaved: onDataChanged)
        }
        .sheet(item: $editingRecord) { record in
            LogServiceSheet(vehicle: vehicle, existingRecord: record, onSaved: onDataChanged)
        }
    }

    private var summaryBar: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text("TOTAL SPEND")
                    .font(.caption2.bold())
                    .tracking(0.5)
                    .foregroundStyle(Theme.muted)
                Text(CarsFormat.currency(vehicle.totalServiceSpend))
                    .font(.title3.bold())
                    .monospacedDigit()
                    .foregroundStyle(Theme.cream)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .nightCard()

            VStack(alignment: .leading, spacing: 3) {
                Text("THIS YEAR")
                    .font(.caption2.bold())
                    .tracking(0.5)
                    .foregroundStyle(Theme.muted)
                Text(CarsFormat.currency(currentYearSpend))
                    .font(.title3.bold())
                    .monospacedDigit()
                    .foregroundStyle(Theme.gold)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .nightCard()
        }
    }

    private var emptyCard: some View {
        VStack(spacing: 10) {
            Image(systemName: "wrench.and.screwdriver")
                .font(.largeTitle)
                .foregroundStyle(Theme.sky)
            Text("No Service Records Yet")
                .font(.headline)
                .foregroundStyle(Theme.cream)
            Text("Log oil changes, tire replacements, repairs, and inspections to build a complete service history.")
                .font(.caption)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 320)
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .nightCard()
    }

    private func recordCard(_ record: ServiceRecord) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: record.category.symbolName)
                    .font(.subheadline)
                    .foregroundStyle(Theme.sky)
                    .frame(width: 30, height: 30)
                    .background(Theme.sky.opacity(0.14), in: RoundedRectangle(cornerRadius: 8))

                VStack(alignment: .leading, spacing: 2) {
                    Text(record.title)
                        .font(.subheadline.bold())
                        .foregroundStyle(Theme.cream)
                    HStack(spacing: 6) {
                        Text(CarsFormat.shortDate(record.date))
                        if let odo = record.odometer {
                            Text("· \(CarsFormat.odometer(odo))")
                        }
                    }
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundStyle(Theme.muted)
                }

                Spacer(minLength: 4)

                if let cost = record.cost {
                    Text(CarsFormat.currency(cost))
                        .font(.subheadline.bold())
                        .monospacedDigit()
                        .foregroundStyle(Theme.gold)
                }
            }

            if !record.shopName.isEmpty {
                Label(record.shopName, systemImage: "building.2.fill")
                    .font(.caption)
                    .foregroundStyle(Theme.muted)
            }

            if !record.notes.isEmpty {
                Text(record.notes)
                    .font(.caption)
                    .foregroundStyle(Theme.cream.opacity(0.85))
            }
        }
        .padding(12)
        .nightCard()
        .contentShape(RoundedRectangle(cornerRadius: 12))
        .onTapGesture {
            editingRecord = record
        }
        .contextMenu {
            Button {
                editingRecord = record
            } label: {
                Label("Edit Record", systemImage: "pencil")
            }
            Divider()
            Button(role: .destructive) {
                modelContext.delete(record)
                try? modelContext.save()
                onDataChanged()
            } label: {
                Label("Delete Record", systemImage: "trash")
            }
        }
    }
}
