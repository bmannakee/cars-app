import Foundation

public struct GarageBackup: Codable, Equatable, Sendable {
    public static let currentSchemaVersion = 1

    public let schemaVersion: Int
    public let exportedAt: Date
    public let vehicles: [VehicleBackup]

    public init(
        schemaVersion: Int = Self.currentSchemaVersion,
        exportedAt: Date = Date(),
        vehicles: [VehicleBackup]
    ) {
        self.schemaVersion = schemaVersion
        self.exportedAt = exportedAt
        self.vehicles = vehicles
    }

    public static func encode(_ backup: GarageBackup) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(backup)
    }

    public static func decode(_ data: Data) throws -> GarageBackup {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(GarageBackup.self, from: data)
    }
}

public struct VehicleBackup: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public let nickname: String
    public let year: Int
    public let make: String
    public let model: String
    public let trim: String
    public let exteriorColor: String
    public let vin: String
    public let driverName: String
    public let odometer: Int
    public let odometerUpdatedAt: Date?
    public let licensePlate: String
    public let plateState: String
    public let plateExpiration: Date?
    public let inspectionExpiration: Date?
    public let insuranceCarrier: String
    public let insurancePolicyNumber: String
    public let insuranceExpiration: Date?
    public let insuranceAgentName: String
    public let insuranceAgentPhone: String
    public let roadsidePhone: String
    public let insuranceNotes: String
    public let tireSize: String
    public let oilType: String
    public let fuelType: String
    public let purchaseDate: Date?
    public let purchasePrice: Double?
    public let notes: String
    public let isSample: Bool
    public let schedules: [ScheduleBackup]
    public let serviceRecords: [ServiceRecordBackup]
    public let documents: [DocumentBackup]

    public init(
        id: UUID = UUID(),
        nickname: String = "",
        year: Int,
        make: String,
        model: String,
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
        notes: String = "",
        isSample: Bool = false,
        schedules: [ScheduleBackup] = [],
        serviceRecords: [ServiceRecordBackup] = [],
        documents: [DocumentBackup] = []
    ) {
        self.id = id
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
        self.isSample = isSample
        self.schedules = schedules
        self.serviceRecords = serviceRecords
        self.documents = documents
    }
}

public struct ScheduleBackup: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public let title: String
    public let category: MaintenanceCategory
    public let intervalMiles: Int?
    public let intervalMonths: Int?
    public let lastCompletedDate: Date?
    public let lastCompletedOdometer: Int?
    public let notes: String

    public init(
        id: UUID = UUID(),
        title: String,
        category: MaintenanceCategory,
        intervalMiles: Int? = nil,
        intervalMonths: Int? = nil,
        lastCompletedDate: Date? = nil,
        lastCompletedOdometer: Int? = nil,
        notes: String = ""
    ) {
        self.id = id
        self.title = title
        self.category = category
        self.intervalMiles = intervalMiles
        self.intervalMonths = intervalMonths
        self.lastCompletedDate = lastCompletedDate
        self.lastCompletedOdometer = lastCompletedOdometer
        self.notes = notes
    }
}

public struct ServiceRecordBackup: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public let date: Date
    public let title: String
    public let category: MaintenanceCategory
    public let odometer: Int?
    public let cost: Double?
    public let shopName: String
    public let notes: String

    public init(
        id: UUID = UUID(),
        date: Date,
        title: String,
        category: MaintenanceCategory,
        odometer: Int? = nil,
        cost: Double? = nil,
        shopName: String = "",
        notes: String = ""
    ) {
        self.id = id
        self.date = date
        self.title = title
        self.category = category
        self.odometer = odometer
        self.cost = cost
        self.shopName = shopName
        self.notes = notes
    }
}

public struct DocumentBackup: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public let title: String
    public let category: DocumentCategory
    public let fileExtension: String
    public let isPDF: Bool
    public let addedAt: Date
    public let notes: String
    public let fileData: Data?

    public init(
        id: UUID = UUID(),
        title: String,
        category: DocumentCategory,
        fileExtension: String,
        isPDF: Bool,
        addedAt: Date,
        notes: String = "",
        fileData: Data? = nil
    ) {
        self.id = id
        self.title = title
        self.category = category
        self.fileExtension = fileExtension
        self.isPDF = isPDF
        self.addedAt = addedAt
        self.notes = notes
        self.fileData = fileData
    }
}
