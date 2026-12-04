# Architecture

Structured along the same lines as Nightpass (`space-station-tracker/ios`): domain rules live in a pure Swift package with zero UI dependencies, while the iOS/iPadOS target handles SwiftData persistence, CloudKit sync, notifications, and SwiftUI views.

## Layers

```
Views (SwiftUI)           ContentView · Garage/ · Vehicle/ · Maintenance/ · Documents/ · Settings/
        │ reads @Query / @Environment, calls ModelContext & Services
Services & Models         SwiftData @Model (Vehicle, MaintenanceSchedule, ServiceRecord, VehicleDocument)
                          ModelContainerFactory · NotificationManager · BackupService · SampleDataLoader
        │ converts models to immutable Sendable snapshots
CarsCore (Swift package)  MaintenanceEvaluator · MaintenancePresets · AttentionEngine ·
                          ReminderPlanner · VinValidator · CarsFormat · GarageBackup · SampleGarage
```

## Key Decisions

- **CloudKit-safe SwiftData schema**: Every `@Model` property has a default value or is optional; all relationships are optional with explicit inverses; binary attachments use `@Attribute(.externalStorage)`.
- **Graceful iCloud fallback**: `ModelContainerFactory.makeLive()` opens private CloudKit container `iCloud.com.bmannakee.Cars`, and falls back to local SwiftData if CloudKit is unavailable (such as unsigned Simulators), surfacing the active mode in Settings.
- **Adaptive iPhone & iPad navigation**: `ContentView` renders a two-column `NavigationSplitView` on regular widths (iPad) and a native push `NavigationStack` on compact widths (iPhone), sharing all child views.
- **Pure logic in `CarsCore`**: Due-date/mileage urgency calculations, cross-fleet sorting, VIN check-digit validation, reminder scheduling, and versioned JSON backup serialization are all pure `Sendable` code tested via `swift test`.
- **Nightpass design palette (`Theme.swift`)**: Deep navy ground `#0B1020`, elevated panel `#151C38`, hairline indigo border `#2A3566`, warm cream ink `#F2EFE6`, amber gold accent `#FFB84D`, sky blue highlight `#59D1FF`, plus harmonized coral (`#FF6B6B`) and emerald (`#4ADE80`) semantic status colors.
