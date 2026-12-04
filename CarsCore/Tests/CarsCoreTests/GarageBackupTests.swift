import Foundation
import Testing
@testable import CarsCore

@Suite("GarageBackup")
struct GarageBackupTests {
    @Test("Round-trips sample garage JSON losslessly")
    func roundTripsSampleGarage() throws {
        let now = Date(timeIntervalSince1970: 1_780_000_000)
        let vehicles = SampleGarage.makeVehicles(now: now)
        #expect(vehicles.count == 4)

        let backup = GarageBackup(exportedAt: now, vehicles: vehicles)
        let data = try GarageBackup.encode(backup)
        let decoded = try GarageBackup.decode(data)

        #expect(decoded.schemaVersion == GarageBackup.currentSchemaVersion)
        #expect(decoded.vehicles.count == 4)
        #expect(decoded.vehicles[0].make == "Subaru")
        #expect(decoded.vehicles[1].schedules.count == 3)
        #expect(decoded.vehicles[2].serviceRecords.count == 2)
    }
}
