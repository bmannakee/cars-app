import CarsCore
import Foundation
import SwiftData

/// A single vehicle in the user's garage.
/// All properties have defaults or are optional for SwiftData + CloudKit compatibility.
@Model
final class Vehicle {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var sortOrder: Int = 0
    var accentID: String = "gold"
    var isSample: Bool = false

    // MARK: - Profile
    var nickname: String = ""
    var year: Int = Calendar.current.component(.year, from: Date())
    var make: String = ""
    var model: String = ""
    var trim: String = ""
    var exteriorColor: String = ""
    var vin: String = ""
    var driverName: String = ""
    var odometer: Int = 0
    var odometerUpdatedAt: Date?

    // MARK: - Registration & Plates
    var licensePlate: String = ""
    var plateState: String = ""
    var plateExpiration: Date?
    var inspectionExpiration: Date?

    // MARK: - Insurance
    var insuranceCarrier: String = ""
    var insurancePolicyNumber: String = ""
    var insuranceExpiration: Date?
    var insuranceAgentName: String = ""
    var insuranceAgentPhone: String = ""
    var roadsidePhone: String = ""
    var insuranceNotes: String = ""

    // MARK: - Specs & Purchase
    var tireSize: String = ""
    var oilType: String = ""
    var fuelType: String = ""
    var purchaseDate: Date?
    var purchasePrice: Double?
    var notes: String = ""

    // MARK: - Relationships (optional for CloudKit)
    @Relationship(deleteRule: .cascade, inverse: \MaintenanceSchedule.vehicle)
    var schedules: [MaintenanceSchedule]? = []

    @Relationship(deleteRule: .cascade, inverse: \ServiceRecord.vehicle)
    var serviceRecords: [ServiceRecord]? = []

    @Relationship(deleteRule: .cascade, inverse: \VehicleDocument.vehicle)
    var documents: [VehicleDocument]? = []

    init(
        id: UUID = UUID(),
        createdAt: Date = Date(),
        sortOrder: Int = 0,
        accentID: String = "gold",
        isSample: Bool = false,
        nickname: String = "",
        year: Int = Calendar.current.component(.year, from: Date()),
        make: String = "",
        model: String = "",
        trim: String = "",
        exteriorColor: String = "",
        vin: String = "",
        driverName: String = "",
        odometer: Int = 0,
        odometerUpdatedAt: Date? = nil,
        licensePlate: String = "",
        plateState: String = "",
        plateExpiration: Date? = nil,
        inspectionExpiration: Date? = nil,
        insuranceCarrier: String = "",
        insurancePolicyNumber: String = "",
        insuranceExpiration: Date? = nil,
        insuranceAgentName: String = "",
        insuranceAgentPhone: String = "",
        roadsidePhone: String = "",
        insuranceNotes: String = "",
        tireSize: String = "",
        oilType: String = "",
        fuelType: String = "",
        purchaseDate: Date? = nil,
        purchasePrice: Double? = nil,
        notes: String = ""
    ) {
        self.id = id
        self.createdAt = createdAt
        self.sortOrder = sortOrder
        self.accentID = accentID
        self.isSample = isSample
        self.nickname = nickname
        self.year = year
        self.make = make
        self.model = model
        self.trim = trim
        self.exteriorColor = exteriorColor
        self.vin = vin
        self.driverName = driverName
        self.odometer = odometer
        self.odometerUpdatedAt = odometerUpdatedAt
        self.licensePlate = licensePlate
        self.plateState = plateState
        self.plateExpiration = plateExpiration
        self.inspectionExpiration = inspectionExpiration
        self.insuranceCarrier = insuranceCarrier
        self.insurancePolicyNumber = insurancePolicyNumber
        self.insuranceExpiration = insuranceExpiration
        self.insuranceAgentName = insuranceAgentName
        self.insuranceAgentPhone = insuranceAgentPhone
        self.roadsidePhone = roadsidePhone
        self.insuranceNotes = insuranceNotes
        self.tireSize = tireSize
        self.oilType = oilType
        self.fuelType = fuelType
        self.purchaseDate = purchaseDate
        self.purchasePrice = purchasePrice
        self.notes = notes
    }

    var yearMakeModel: String {
        let parts = [year > 0 ? String(year) : "", make, model]
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        return parts.isEmpty ? "Untitled Vehicle" : parts.joined(separator: " ")
    }

    var displayName: String {
        let trimmed = nickname.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? yearMakeModel : trimmed
    }

    var secondaryTitle: String {
        let trimmed = nickname.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return trim.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return [yearMakeModel, trim]
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .joined(separator: " · ")
    }

    var formattedPlate: String {
        let plate = licensePlate.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        let state = plateState.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if plate.isEmpty { return "" }
        return state.isEmpty ? plate : "\(state) · \(plate)"
    }

    var safeSchedules: [MaintenanceSchedule] {
        schedules ?? []
    }

    var safeServiceRecords: [ServiceRecord] {
        (serviceRecords ?? []).sorted { $0.date > $1.date }
    }

    var safeDocuments: [VehicleDocument] {
        (documents ?? []).sorted { $0.addedAt > $1.addedAt }
    }

    var totalServiceSpend: Double {
        (serviceRecords ?? []).compactMap(\.cost).reduce(0, +)
    }

    func snapshot() -> VehicleSnapshot {
        VehicleSnapshot(
            id: id,
            displayName: displayName,
            driverName: driverName,
            licensePlate: licensePlate,
            odometer: odometer,
            plateExpiration: plateExpiration,
            inspectionExpiration: inspectionExpiration,
            insuranceExpiration: insuranceExpiration,
            schedules: safeSchedules.map { $0.snapshot() }
        )
    }
}
