import CarsCore
import SwiftUI

/// Overview tab: attention callouts, quick-access documents, identity/VIN, plates, insurance, and specs.
struct VehicleOverviewTab: View {
    let vehicle: Vehicle
    var onUpdateOdometer: () -> Void
    var onOpenMaintenance: () -> Void
    var onOpenDocument: (VehicleDocument) -> Void

    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var showSpecs = true

    private var attentionItems: [AttentionItem] {
        AttentionEngine.evaluate(vehicles: [vehicle.snapshot()])
    }

    private var quickDocs: [VehicleDocument] {
        vehicle.safeDocuments.filter {
            $0.category == .insuranceCard || $0.category == .registration
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            if !attentionItems.isEmpty {
                attentionCard
            }

            if !quickDocs.isEmpty {
                quickDocsSection
            }

            if sizeClass == .regular {
                // Two-column layout on iPad for effortless scanning.
                HStack(alignment: .top, spacing: 16) {
                    VStack(spacing: 16) {
                        identityCard
                        registrationCard
                    }
                    .frame(maxWidth: .infinity)

                    VStack(spacing: 16) {
                        insuranceCard
                        specsCard
                    }
                    .frame(maxWidth: .infinity)
                }
            } else {
                identityCard
                registrationCard
                insuranceCard
                specsCard
            }
        }
    }

    private var attentionCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionLabel("Attention Needed", color: Theme.overdue)
            VStack(spacing: 8) {
                ForEach(attentionItems) { item in
                    Button {
                        if case .maintenance = item.kind {
                            onOpenMaintenance()
                        }
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: item.kind.symbolName)
                                .foregroundStyle(Theme.color(for: item.urgency))
                                .frame(width: 24)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.title)
                                    .font(.subheadline.bold())
                                    .foregroundStyle(Theme.cream)
                                Text(item.detail)
                                    .font(.caption)
                                    .monospacedDigit()
                                    .foregroundStyle(Theme.color(for: item.urgency))
                            }
                            Spacer()
                            UrgencyBadge(urgency: item.urgency)
                        }
                        .padding(12)
                        .nightCard(
                            highlighted: item.urgency == .overdue,
                            accent: Theme.color(for: item.urgency)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var quickDocsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionLabel("Quick Access Cards", color: Theme.sky)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(quickDocs) { doc in
                        Button {
                            onOpenDocument(doc)
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: doc.category.symbolName)
                                    .foregroundStyle(Theme.sky)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(doc.title)
                                        .font(.caption.bold())
                                        .foregroundStyle(Theme.cream)
                                        .lineLimit(1)
                                    Text(doc.category.displayName)
                                        .font(.caption2)
                                        .foregroundStyle(Theme.muted)
                                }
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .nightCard(highlighted: true, accent: Theme.sky, cornerRadius: 10)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var identityCard: some View {
        let vinValidation = VinValidator.validate(vehicle.vin)
        return VStack(alignment: .leading, spacing: 10) {
            SectionLabel("Vehicle & Driver")
            VStack(spacing: 10) {
                CopyableRow(label: "Driver", value: vehicle.driverName, allowCopy: false)
                Divider().overlay(Theme.line)
                CopyableRow(label: "VIN", value: vehicle.vin, monospaced: true, allowCopy: !vehicle.vin.isEmpty)
                if case .checkDigitMismatch = vinValidation {
                    Text(vinValidation.message ?? "")
                        .font(.caption2)
                        .foregroundStyle(Theme.gold)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
                Divider().overlay(Theme.line)
                HStack {
                    Text("Odometer")
                        .font(.subheadline)
                        .foregroundStyle(Theme.muted)
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Button {
                            onUpdateOdometer()
                        } label: {
                            Text(CarsFormat.odometer(vehicle.odometer))
                                .font(.subheadline.bold())
                                .monospacedDigit()
                                .foregroundStyle(Theme.sky)
                        }
                        .buttonStyle(.plain)
                        if let updated = vehicle.odometerUpdatedAt {
                            Text("Updated \(CarsFormat.shortDate(updated))")
                                .font(.caption2)
                                .foregroundStyle(Theme.muted)
                        }
                    }
                }
                if !vehicle.exteriorColor.isEmpty {
                    Divider().overlay(Theme.line)
                    CopyableRow(label: "Color", value: vehicle.exteriorColor, allowCopy: false)
                }
            }
            .padding(14)
            .nightCard()
        }
    }

    private var registrationCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel("Registration & Plates")
            VStack(spacing: 10) {
                CopyableRow(
                    label: "License Plate",
                    value: vehicle.formattedPlate,
                    monospaced: true,
                    allowCopy: !vehicle.licensePlate.isEmpty
                )
                Divider().overlay(Theme.line)
                expirationRow(label: "Plate Expires", date: vehicle.plateExpiration)
                if vehicle.inspectionExpiration != nil {
                    Divider().overlay(Theme.line)
                    expirationRow(label: "Inspection", date: vehicle.inspectionExpiration)
                }
            }
            .padding(14)
            .nightCard()
        }
    }

    private var insuranceCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel("Insurance")
            VStack(spacing: 10) {
                CopyableRow(label: "Carrier", value: vehicle.insuranceCarrier, allowCopy: false)
                Divider().overlay(Theme.line)
                CopyableRow(
                    label: "Policy #",
                    value: vehicle.insurancePolicyNumber,
                    monospaced: true,
                    allowCopy: !vehicle.insurancePolicyNumber.isEmpty
                )
                Divider().overlay(Theme.line)
                expirationRow(label: "Renewal", date: vehicle.insuranceExpiration)

                if !vehicle.insuranceAgentName.isEmpty {
                    Divider().overlay(Theme.line)
                    CopyableRow(label: "Agent", value: vehicle.insuranceAgentName, allowCopy: false)
                }
                if !vehicle.insuranceAgentPhone.isEmpty {
                    Divider().overlay(Theme.line)
                    PhoneRow(label: "Agent Phone", phone: vehicle.insuranceAgentPhone)
                }
                if !vehicle.roadsidePhone.isEmpty {
                    Divider().overlay(Theme.line)
                    PhoneRow(label: "Roadside", phone: vehicle.roadsidePhone)
                }
                if !vehicle.insuranceNotes.isEmpty {
                    Divider().overlay(Theme.line)
                    Text(vehicle.insuranceNotes)
                        .font(.caption)
                        .foregroundStyle(Theme.muted)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(14)
            .nightCard()
        }
    }

    private var specsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Collapsible(title: "Specs, Purchase & Notes", isExpanded: $showSpecs) {
                VStack(spacing: 10) {
                    CopyableRow(label: "Tire Size", value: vehicle.tireSize, monospaced: true, allowCopy: !vehicle.tireSize.isEmpty)
                    Divider().overlay(Theme.line)
                    CopyableRow(label: "Oil Type", value: vehicle.oilType, allowCopy: !vehicle.oilType.isEmpty)
                    Divider().overlay(Theme.line)
                    CopyableRow(label: "Fuel", value: vehicle.fuelType, allowCopy: false)
                    if let purchaseDate = vehicle.purchaseDate {
                        Divider().overlay(Theme.line)
                        CopyableRow(label: "Purchased", value: CarsFormat.shortDate(purchaseDate), allowCopy: false)
                    }
                    if let purchasePrice = vehicle.purchasePrice {
                        Divider().overlay(Theme.line)
                        CopyableRow(label: "Price", value: CarsFormat.currency(purchasePrice), allowCopy: false)
                    }
                    if !vehicle.notes.isEmpty {
                        Divider().overlay(Theme.line)
                        Text(vehicle.notes)
                            .font(.subheadline)
                            .foregroundStyle(Theme.cream.opacity(0.9))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(14)
                .nightCard()
            }
        }
    }

    private func expirationRow(label: String, date: Date?) -> some View {
        let (urgency, days) = AttentionEngine.evaluateDate(date)
        return HStack(alignment: .center, spacing: 10) {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(Theme.muted)
                .frame(minWidth: 92, alignment: .leading)
            Spacer()
            if let date {
                VStack(alignment: .trailing, spacing: 2) {
                    Text(CarsFormat.shortDate(date))
                        .font(.subheadline)
                        .monospacedDigit()
                        .foregroundStyle(Theme.cream)
                    if let days {
                        Text(CarsFormat.relativeExpiration(days: days))
                            .font(.caption2.bold())
                            .monospacedDigit()
                            .foregroundStyle(Theme.color(for: urgency))
                    }
                }
            } else {
                Text("Not set")
                    .font(.subheadline)
                    .foregroundStyle(Theme.muted)
            }
        }
    }
}
