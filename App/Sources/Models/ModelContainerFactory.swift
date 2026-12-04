import Foundation
import SwiftData

enum StorageMode: Equatable, Sendable {
    case iCloud(containerID: String)
    case localFallback(reason: String)

    var title: String {
        switch self {
        case .iCloud: "iCloud Sync Active"
        case .localFallback: "On-Device Storage"
        }
    }

    var detail: String {
        switch self {
        case .iCloud(let containerID):
            "Private CloudKit database (\(containerID)) syncs automatically across your iPhone and iPad."
        case .localFallback(let reason):
            "Stored locally on this device. (\(reason))"
        }
    }
}

enum ModelContainerFactory {
    static let cloudKitContainerID = "iCloud.com.bmannakee.Cars"

    static var schema: Schema {
        Schema([
            Vehicle.self,
            MaintenanceSchedule.self,
            ServiceRecord.self,
            VehicleDocument.self,
        ])
    }

    static func makeLive() -> (container: ModelContainer, mode: StorageMode) {
        let cloudConfig = ModelConfiguration(
            "Cars",
            schema: schema,
            isStoredInMemoryOnly: false,
            cloudKitDatabase: .private(cloudKitContainerID)
        )

        do {
            let container = try ModelContainer(for: schema, configurations: [cloudConfig])
            return (container, .iCloud(containerID: cloudKitContainerID))
        } catch {
            // Gracefully fall back to local SwiftData when CloudKit isn't available
            // (for example on a Simulator without an iCloud account signed in).
            let localConfig = ModelConfiguration(
                "CarsLocal",
                schema: schema,
                isStoredInMemoryOnly: false,
                cloudKitDatabase: .none
            )
            do {
                let container = try ModelContainer(for: schema, configurations: [localConfig])
                return (container, .localFallback(reason: "iCloud unavailable in this environment"))
            } catch {
                fatalError("Failed to create SwiftData ModelContainer: \(error)")
            }
        }
    }

    static func makeInMemory() -> ModelContainer {
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Failed to create in-memory ModelContainer: \(error)")
        }
    }
}
