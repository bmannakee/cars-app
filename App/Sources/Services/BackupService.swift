import CarsCore
import Foundation
import SwiftData
import SwiftUI
import UniformTypeIdentifiers

struct GarageBackupDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }

    let data: Data

    init(data: Data) {
        self.data = data
    }

    init(configuration: ReadConfiguration) throws {
        self.data = configuration.file.regularFileContents ?? Data()
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}

struct ImportSummary: Equatable {
    let addedVehicles: Int
    let skippedExisting: Int
}

@MainActor
enum BackupService {
    static func exportBackup(vehicles: [Vehicle], includeAttachments: Bool = true) throws -> Data {
        let vehicleBackups = vehicles.map { vehicle in
            VehicleBackup(
                id: vehicle.id,
                nickname: vehicle.nickname,
                year: vehicle.year,
                make: vehicle.make,
                model: vehicle.model,
                trim: vehicle.trim,
                exteriorColor: vehicle.exteriorColor,
                vin: vehicle.vin,
                driverName: vehicle.driverName,
                odometer: vehicle.odometer,
                odometerUpdatedAt: vehicle.odometerUpdatedAt,
                licensePlate: vehicle.licensePlate,
                plateState: vehicle.plateState,
                plateExpiration: vehicle.plateExpiration,
                inspectionExpiration: vehicle.inspectionExpiration,
                insuranceCarrier: vehicle.insuranceCarrier,
                insurancePolicyNumber: vehicle.insurancePolicyNumber,
                insuranceExpiration: vehicle.insuranceExpiration,
                insuranceAgentName: vehicle.insuranceAgentName,
                insuranceAgentPhone: vehicle.insuranceAgentPhone,
                roadsidePhone: vehicle.roadsidePhone,
                insuranceNotes: vehicle.insuranceNotes,
                tireSize: vehicle.tireSize,
                oilType: vehicle.oilType,
                fuelType: vehicle.fuelType,
                purchaseDate: vehicle.purchaseDate,
                purchasePrice: vehicle.purchasePrice,
                notes: vehicle.notes,
                isSample: vehicle.isSample,
                schedules: vehicle.safeSchedules.map { sched in
                    ScheduleBackup(
                        id: sched.id,
                        title: sched.title,
                        category: sched.category,
                        intervalMiles: sched.intervalMiles,
                        intervalMonths: sched.intervalMonths,
                        lastCompletedDate: sched.lastCompletedDate,
                        lastCompletedOdometer: sched.lastCompletedOdometer,
                        notes: sched.notes
                    )
                },
                serviceRecords: vehicle.safeServiceRecords.map { rec in
                    ServiceRecordBackup(
                        id: rec.id,
                        date: rec.date,
                        title: rec.title,
                        category: rec.category,
                        odometer: rec.odometer,
                        cost: rec.cost,
                        shopName: rec.shopName,
                        notes: rec.notes
                    )
                },
                documents: vehicle.safeDocuments.map { doc in
                    DocumentBackup(
                        id: doc.id,
                        title: doc.title,
                        category: doc.category,
                        fileExtension: doc.fileExtension,
                        isPDF: doc.isPDF,
                        addedAt: doc.addedAt,
                        notes: doc.notes,
                        fileData: includeAttachments ? doc.fileData : nil
                    )
                }
            )
        }

        let backup = GarageBackup(vehicles: vehicleBackups)
        return try GarageBackup.encode(backup)
    }

    static func importBackup(data: Data, into context: ModelContext, existingVehicles: [Vehicle]) throws -> ImportSummary {
        let backup = try GarageBackup.decode(data)
        let existingIDs = Set(existingVehicles.map(\.id))
        let accentIDs = Theme.vehicleAccents.map(\.id)

        var added = 0
        var skipped = 0
        var nextOrder = (existingVehicles.map(\.sortOrder).max() ?? -1) + 1

        for dto in backup.vehicles {
            if existingIDs.contains(dto.id) {
                skipped += 1
                continue
            }

            let accent = accentIDs[nextOrder % accentIDs.count]
            insert(dto: dto, into: context, sortOrder: nextOrder, accentID: accent)
            nextOrder += 1
            added += 1
        }

        try context.save()
        return ImportSummary(addedVehicles: added, skippedExisting: skipped)
    }

    static func insert(dto: VehicleBackup, into context: ModelContext, sortOrder: Int, accentID: String) {
        let vehicle = Vehicle(
            id: dto.id,
            sortOrder: sortOrder,
            accentID: accentID,
            isSample: dto.isSample,
            nickname: dto.nickname,
            year: dto.year,
            make: dto.make,
            model: dto.model,
            trim: dto.trim,
            exteriorColor: dto.exteriorColor,
            vin: dto.vin,
            driverName: dto.driverName,
            odometer: dto.odometer,
            odometerUpdatedAt: dto.odometerUpdatedAt,
            licensePlate: dto.licensePlate,
            plateState: dto.plateState,
            plateExpiration: dto.plateExpiration,
            inspectionExpiration: dto.inspectionExpiration,
            insuranceCarrier: dto.insuranceCarrier,
            insurancePolicyNumber: dto.insurancePolicyNumber,
            insuranceExpiration: dto.insuranceExpiration,
            insuranceAgentName: dto.insuranceAgentName,
            insuranceAgentPhone: dto.insuranceAgentPhone,
            roadsidePhone: dto.roadsidePhone,
            insuranceNotes: dto.insuranceNotes,
            tireSize: dto.tireSize,
            oilType: dto.oilType,
            fuelType: dto.fuelType,
            purchaseDate: dto.purchaseDate,
            purchasePrice: dto.purchasePrice,
            notes: dto.notes
        )
        context.insert(vehicle)

        for sched in dto.schedules {
            let model = MaintenanceSchedule(
                id: sched.id,
                title: sched.title,
                category: sched.category,
                intervalMiles: sched.intervalMiles,
                intervalMonths: sched.intervalMonths,
                lastCompletedDate: sched.lastCompletedDate,
                lastCompletedOdometer: sched.lastCompletedOdometer,
                notes: sched.notes,
                vehicle: vehicle
            )
            context.insert(model)
        }

        for rec in dto.serviceRecords {
            let model = ServiceRecord(
                id: rec.id,
                date: rec.date,
                title: rec.title,
                category: rec.category,
                odometer: rec.odometer,
                cost: rec.cost,
                shopName: rec.shopName,
                notes: rec.notes,
                vehicle: vehicle
            )
            context.insert(model)
        }

        for doc in dto.documents {
            let model = VehicleDocument(
                id: doc.id,
                title: doc.title,
                category: doc.category,
                fileExtension: doc.fileExtension,
                isPDF: doc.isPDF,
                addedAt: doc.addedAt,
                notes: doc.notes,
                fileData: doc.fileData,
                vehicle: vehicle
            )
            context.insert(model)
        }
    }
}
