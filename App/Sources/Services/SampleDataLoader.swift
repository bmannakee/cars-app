import CarsCore
import Foundation
import SwiftData

@MainActor
enum SampleDataLoader {
    static func loadSampleGarage(into context: ModelContext, existingVehicles: [Vehicle]) {
        // Avoid duplicating sample vehicles if already loaded.
        if existingVehicles.contains(where: \.isSample) { return }

        let samples = SampleGarage.makeVehicles()
        let accentIDs = ["sky", "gold", "coral", "emerald"]
        var nextOrder = (existingVehicles.map(\.sortOrder).max() ?? -1) + 1

        for (index, dto) in samples.enumerated() {
            let accent = accentIDs[index % accentIDs.count]
            BackupService.insert(dto: dto, into: context, sortOrder: nextOrder, accentID: accent)
            nextOrder += 1
        }
        try? context.save()
    }

    static func removeSampleGarage(from context: ModelContext, existingVehicles: [Vehicle]) {
        for vehicle in existingVehicles where vehicle.isSample {
            context.delete(vehicle)
        }
        try? context.save()
    }
}
