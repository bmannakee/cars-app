import Foundation

/// Four realistic sample vehicles so the user can explore the full UI (including overdue,
/// due-soon, and up-to-date states) from Settings whenever they like.
public enum SampleGarage {
    public static func makeVehicles(now: Date = Date(), calendar: Calendar = .current) -> [VehicleBackup] {
        func days(_ offset: Int) -> Date {
            calendar.date(byAdding: .day, value: offset, to: now) ?? now
        }
        func months(_ offset: Int) -> Date {
            calendar.date(byAdding: .month, value: offset, to: now) ?? now
        }

        let outback = VehicleBackup(
            nickname: "Trail Wagon",
            year: 2022,
            make: "Subaru",
            model: "Outback",
            trim: "Wilderness",
            exteriorColor: "Geyser Blue",
            vin: "4S4BTGPD9N3184920",
            driverName: "Brian",
            odometer: 42_650,
            odometerUpdatedAt: days(-3),
            licensePlate: "AZX-4821",
            plateState: "AZ",
            plateExpiration: days(18), // Due soon!
            inspectionExpiration: months(8),
            insuranceCarrier: "USAA",
            insurancePolicyNumber: "01482-99-41A",
            insuranceExpiration: months(4),
            insuranceAgentName: "USAA Claims & Policy",
            insuranceAgentPhone: "800-531-8722",
            roadsidePhone: "800-531-8555",
            insuranceNotes: "Full coverage · $500 collision / $250 comprehensive · glass included",
            tireSize: "225/65R17",
            oilType: "0W-20 Full Synthetic",
            fuelType: "87 Regular Unleaded",
            purchaseDate: months(-44),
            purchasePrice: 39_800,
            notes: "Roof rack crossbar key is in the center console pouch.",
            isSample: true,
            schedules: [
                ScheduleBackup(
                    title: "Oil & Filter Change",
                    category: .oilAndFluids,
                    intervalMiles: 6_000,
                    intervalMonths: 6,
                    lastCompletedDate: months(-4),
                    lastCompletedOdometer: 37_000,
                    notes: "Subaru OEM filter + crush washer"
                ),
                ScheduleBackup(
                    title: "Tire Rotation",
                    category: .tiresAndBrakes,
                    intervalMiles: 6_000,
                    intervalMonths: 6,
                    lastCompletedDate: months(-4),
                    lastCompletedOdometer: 37_000
                ),
                ScheduleBackup(
                    title: "Cabin Air Filter",
                    category: .filters,
                    intervalMiles: 15_000,
                    intervalMonths: 12,
                    lastCompletedDate: months(-10),
                    lastCompletedOdometer: 30_200
                ),
                ScheduleBackup(
                    title: "Brake Fluid Flush",
                    category: .oilAndFluids,
                    intervalMiles: 30_000,
                    intervalMonths: 36,
                    lastCompletedDate: months(-14),
                    lastCompletedOdometer: 29_500
                ),
            ],
            serviceRecords: [
                ServiceRecordBackup(
                    date: months(-4),
                    title: "Oil Change & Tire Rotation",
                    category: .oilAndFluids,
                    odometer: 37_000,
                    cost: 118.40,
                    shopName: "Desert Import Service",
                    notes: "5.1 qt 0W-20 synthetic, rotated all 5 tires including full-size spare."
                ),
                ServiceRecordBackup(
                    date: months(-10),
                    title: "30k Mile Service & Filters",
                    category: .filters,
                    odometer: 30_200,
                    cost: 412.00,
                    shopName: "Desert Import Service",
                    notes: "Replaced cabin & engine air filters, differential fluid check."
                ),
            ]
        )

        let civic = VehicleBackup(
            nickname: "Commuter",
            year: 2019,
            make: "Honda",
            model: "Civic",
            trim: "Sport Touring Hatchback",
            exteriorColor: "Sonic Gray Pearl",
            vin: "SHHFK7H93KU219405",
            driverName: "Sarah",
            odometer: 68_420,
            odometerUpdatedAt: days(-5),
            licensePlate: "KLM-9034",
            plateState: "AZ",
            plateExpiration: months(7),
            inspectionExpiration: months(7),
            insuranceCarrier: "USAA",
            insurancePolicyNumber: "01482-99-41A",
            insuranceExpiration: months(4),
            insuranceAgentName: "USAA Claims & Policy",
            insuranceAgentPhone: "800-531-8722",
            roadsidePhone: "800-531-8555",
            insuranceNotes: "Full coverage · $500 deductible",
            tireSize: "235/40R18",
            oilType: "0W-20 Full Synthetic",
            fuelType: "91 Premium Recommended",
            purchaseDate: months(-72),
            purchasePrice: 28_450,
            notes: "Wheel lock key in glovebox.",
            isSample: true,
            schedules: [
                ScheduleBackup(
                    title: "Oil & Filter Change",
                    category: .oilAndFluids,
                    intervalMiles: 5_000,
                    intervalMonths: 6,
                    lastCompletedDate: months(-7),
                    lastCompletedOdometer: 63_100, // Overdue by 320 mi & ~1 mo!
                    notes: "Check oil dilution on 1.5T"
                ),
                ScheduleBackup(
                    title: "Brake Pad & Rotor Inspection",
                    category: .tiresAndBrakes,
                    intervalMiles: 15_000,
                    intervalMonths: 12,
                    lastCompletedDate: months(-5),
                    lastCompletedOdometer: 64_000
                ),
                ScheduleBackup(
                    title: "CVT Transmission Fluid",
                    category: .engineAndDrivetrain,
                    intervalMiles: 30_000,
                    intervalMonths: 36,
                    lastCompletedDate: months(-18),
                    lastCompletedOdometer: 52_000
                ),
            ],
            serviceRecords: [
                ServiceRecordBackup(
                    date: months(-5),
                    title: "Front Brake Pads & Rotors",
                    category: .tiresAndBrakes,
                    odometer: 64_000,
                    cost: 485.00,
                    shopName: "Canyon Auto Works",
                    notes: "Akebono ceramic pads + coated rotors."
                ),
                ServiceRecordBackup(
                    date: months(-7),
                    title: "Synthetic Oil & Filter Change",
                    category: .oilAndFluids,
                    odometer: 63_100,
                    cost: 79.95,
                    shopName: "Canyon Auto Works"
                ),
            ]
        )

        let truck = VehicleBackup(
            nickname: "Hauler",
            year: 2021,
            make: "Ford",
            model: "F-150",
            trim: "XLT 3.5L EcoBoost 4x4",
            exteriorColor: "Carbonized Gray",
            vin: "1FTFW1E84MFA48219",
            driverName: "Brian",
            odometer: 54_110,
            odometerUpdatedAt: days(-10),
            licensePlate: "TRK-7712",
            plateState: "AZ",
            plateExpiration: months(5),
            inspectionExpiration: days(29), // Due soon!
            insuranceCarrier: "USAA",
            insurancePolicyNumber: "01482-99-41A",
            insuranceExpiration: days(24), // Due soon!
            insuranceAgentName: "USAA Claims & Policy",
            insuranceAgentPhone: "800-531-8722",
            roadsidePhone: "800-531-8555",
            insuranceNotes: "Includes towing & trailer endorsement",
            tireSize: "275/65R18",
            oilType: "5W-30 Full Synthetic",
            fuelType: "87 Regular (91 when towing)",
            purchaseDate: months(-54),
            purchasePrice: 51_200,
            notes: "Trailer brake controller gain set to 6.5 for utility trailer.",
            isSample: true,
            schedules: [
                ScheduleBackup(
                    title: "Oil & Filter Change",
                    category: .oilAndFluids,
                    intervalMiles: 5_000,
                    intervalMonths: 6,
                    lastCompletedDate: months(-3),
                    lastCompletedOdometer: 50_400
                ),
                ScheduleBackup(
                    title: "Tire Rotation",
                    category: .tiresAndBrakes,
                    intervalMiles: 7_500,
                    intervalMonths: 6,
                    lastCompletedDate: months(-3),
                    lastCompletedOdometer: 50_400
                ),
                ScheduleBackup(
                    title: "Spark Plugs",
                    category: .engineAndDrivetrain,
                    intervalMiles: 60_000,
                    intervalMonths: 60,
                    lastCompletedDate: months(-54),
                    lastCompletedOdometer: 0
                ),
            ],
            serviceRecords: [
                ServiceRecordBackup(
                    date: months(-3),
                    title: "Oil Change & Tire Rotation",
                    category: .oilAndFluids,
                    odometer: 50_400,
                    cost: 129.50,
                    shopName: "Sonoran Ford"
                ),
                ServiceRecordBackup(
                    date: months(-12),
                    title: "New All-Terrain Tires (Set of 4)",
                    category: .tiresAndBrakes,
                    odometer: 41_800,
                    cost: 1_240.00,
                    shopName: "Discount Tire",
                    notes: "Falken Wildpeak A/T3W 275/65R18 with road hazard certificates."
                ),
            ]
        )

        let rav4 = VehicleBackup(
            nickname: "Road Tripper",
            year: 2024,
            make: "Toyota",
            model: "RAV4 Hybrid",
            trim: "XSE AWD",
            exteriorColor: "Cavalry Blue",
            vin: "4T3E6RFV2RU142890",
            driverName: "Family",
            odometer: 14_800,
            odometerUpdatedAt: days(-1),
            licensePlate: "EVR-2209",
            plateState: "AZ",
            plateExpiration: months(10),
            inspectionExpiration: months(22),
            insuranceCarrier: "USAA",
            insurancePolicyNumber: "01482-99-41A",
            insuranceExpiration: months(4),
            insuranceAgentName: "USAA Claims & Policy",
            insuranceAgentPhone: "800-531-8722",
            roadsidePhone: "800-531-8555",
            insuranceNotes: "New car replacement rider active",
            tireSize: "225/60R18",
            oilType: "0W-16 Full Synthetic",
            fuelType: "87 Regular Unleaded",
            purchaseDate: months(-15),
            purchasePrice: 41_600,
            notes: "ToyotaCare complimentary service active through 25,000 miles.",
            isSample: true,
            schedules: [
                ScheduleBackup(
                    title: "Oil & Filter Change",
                    category: .oilAndFluids,
                    intervalMiles: 5_000,
                    intervalMonths: 6,
                    lastCompletedDate: months(-2),
                    lastCompletedOdometer: 11_900
                ),
                ScheduleBackup(
                    title: "Tire Rotation",
                    category: .tiresAndBrakes,
                    intervalMiles: 5_000,
                    intervalMonths: 6,
                    lastCompletedDate: months(-2),
                    lastCompletedOdometer: 11_900
                ),
                ScheduleBackup(
                    title: "Hybrid Battery Intake Filter Check",
                    category: .filters,
                    intervalMiles: 10_000,
                    intervalMonths: 12,
                    lastCompletedDate: months(-4),
                    lastCompletedOdometer: 10_100
                ),
            ],
            serviceRecords: [
                ServiceRecordBackup(
                    date: months(-2),
                    title: "10k Service (ToyotaCare)",
                    category: .oilAndFluids,
                    odometer: 11_900,
                    cost: 0,
                    shopName: "Precision Toyota",
                    notes: "Oil & filter, tire rotation, multi-point inspection."
                ),
            ]
        )

        return [outback, civic, truck, rav4]
    }
}
