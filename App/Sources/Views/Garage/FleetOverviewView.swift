import CarsCore
import SwiftUI

/// Cross-fleet overview: upcoming expirations, overdue maintenance, and a quick roster across all vehicles.
struct FleetOverviewView: View {
    let vehicles: [Vehicle]
    var onSelectVehicle: (UUID) -> Void
    var onAddVehicle: () -> Void
    var onLoadSample: () -> Void

    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var showRoster = true

    private var snapshots: [VehicleSnapshot] {
        vehicles.map { $0.snapshot() }
    }

    private var attentionItems: [AttentionItem] {
        AttentionEngine.evaluate(vehicles: snapshots)
    }

    private var overdueCount: Int {
        attentionItems.filter { $0.urgency == .overdue }.count
    }

    private var dueSoonCount: Int {
        attentionItems.filter { $0.urgency == .dueSoon }.count
    }

    private var totalSpend: Double {
        vehicles.reduce(0) { $0 + $1.totalServiceSpend }
    }

    private var statColumns: [GridItem] {
        let count = sizeClass == .regular ? 4 : 2
        return Array(repeating: GridItem(.flexible(), spacing: 12), count: count)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if vehicles.isEmpty {
                    emptyGarageView
                } else {
                    statsGrid
                    attentionSection
                    fleetRosterSection
                }
            }
            .padding()
            .frame(maxWidth: 1000, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.ground)
        .navigationTitle("Fleet Overview")
        .navigationBarTitleDisplayMode(.large)
    }

    private var emptyGarageView: some View {
        VStack(spacing: 18) {
            Image(systemName: "car.2.fill")
                .font(.system(size: 52))
                .foregroundStyle(Theme.gold)
                .padding(.top, 24)

            VStack(spacing: 6) {
                Text("Your Garage is Empty")
                    .font(.title2.bold())
                    .foregroundStyle(Theme.cream)
                Text("Add your vehicles to track VINs, drivers, plates, insurance, documents, and maintenance schedules — synced via iCloud across iPhone and iPad.")
                    .font(.subheadline)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 420)
            }

            VStack(spacing: 10) {
                Button {
                    onAddVehicle()
                } label: {
                    Label("Add Your First Vehicle", systemImage: "plus")
                        .font(.headline)
                        .frame(maxWidth: 280)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.gold)
                .foregroundStyle(Color.black)

                Button {
                    onLoadSample()
                } label: {
                    Label("Load 4 Sample Vehicles", systemImage: "sparkles")
                        .font(.subheadline.weight(.medium))
                        .frame(maxWidth: 280)
                        .padding(.vertical, 4)
                }
                .buttonStyle(.bordered)
                .tint(Theme.sky)
            }
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .nightCard()
    }

    private var statsGrid: some View {
        LazyVGrid(columns: statColumns, spacing: 12) {
            statTile(
                title: "Vehicles",
                value: "\(vehicles.count)",
                symbol: "car.2.fill",
                color: Theme.sky
            )
            statTile(
                title: "Overdue",
                value: "\(overdueCount)",
                symbol: "exclamationmark.triangle.fill",
                color: overdueCount > 0 ? Theme.overdue : Theme.ok
            )
            statTile(
                title: "Due Soon",
                value: "\(dueSoonCount)",
                symbol: "clock.badge.exclamationmark.fill",
                color: dueSoonCount > 0 ? Theme.gold : Theme.ok
            )
            statTile(
                title: "Logged Spend",
                value: CarsFormat.currency(totalSpend),
                symbol: "wrench.and.screwdriver.fill",
                color: Theme.gold
            )
        }
    }

    private func statTile(title: String, value: String, symbol: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title.uppercased())
                    .font(.caption2.bold())
                    .tracking(0.5)
                    .foregroundStyle(Theme.muted)
                Spacer()
                Image(systemName: symbol)
                    .font(.caption)
                    .foregroundStyle(color)
            }
            Text(value)
                .font(.title2.bold())
                .monospacedDigit()
                .foregroundStyle(Theme.cream)
                .minimumScaleFactor(0.75)
                .lineLimit(1)
        }
        .padding(14)
        .nightCard()
    }

    private var attentionSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(attentionItems.isEmpty ? "Fleet Status" : "Needs Attention (\(attentionItems.count))")

            if attentionItems.isEmpty {
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.title2)
                        .foregroundStyle(Theme.ok)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("All vehicles are up to date")
                            .font(.subheadline.bold())
                            .foregroundStyle(Theme.cream)
                        Text("No overdue or upcoming expirations or maintenance items.")
                            .font(.caption)
                            .foregroundStyle(Theme.muted)
                    }
                    Spacer()
                }
                .padding(14)
                .nightCard()
            } else {
                VStack(spacing: 8) {
                    ForEach(attentionItems) { item in
                        Button {
                            onSelectVehicle(item.vehicleID)
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: item.kind.symbolName)
                                    .font(.body)
                                    .foregroundStyle(Theme.color(for: item.urgency))
                                    .frame(width: 30, height: 30)
                                    .background(Theme.color(for: item.urgency).opacity(0.14), in: RoundedRectangle(cornerRadius: 8))

                                VStack(alignment: .leading, spacing: 2) {
                                    HStack(spacing: 6) {
                                        Text(item.title)
                                            .font(.subheadline.bold())
                                            .foregroundStyle(Theme.cream)
                                        Text("· \(item.vehicleName)")
                                            .font(.caption)
                                            .foregroundStyle(Theme.muted)
                                            .lineLimit(1)
                                    }
                                    Text(item.detail)
                                        .font(.caption)
                                        .monospacedDigit()
                                        .foregroundStyle(Theme.color(for: item.urgency))
                                }

                                Spacer(minLength: 4)

                                Image(systemName: "chevron.right")
                                    .font(.caption.bold())
                                    .foregroundStyle(Theme.muted)
                            }
                            .padding(12)
                            .nightCard(
                                highlighted: item.urgency == .overdue,
                                accent: item.urgency == .overdue ? Theme.overdue : Theme.gold
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var fleetRosterSection: some View {
        Collapsible(title: "Garage Roster", count: vehicles.count, isExpanded: $showRoster) {
            VStack(spacing: 10) {
                ForEach(vehicles) { vehicle in
                    Button {
                        onSelectVehicle(vehicle.id)
                    } label: {
                        VehicleCard(vehicle: vehicle)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.top, 2)
        }
    }
}
