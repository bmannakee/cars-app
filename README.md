# Cars

Personal vehicle tracker for iPhone and iPad, built with SwiftUI, SwiftData + iCloud (CloudKit), and a Nightpass-inspired dark navy & amber aesthetic.

## Features

- **Garage & Fleet Overview** — At-a-glance status across all vehicles with overdue and upcoming alerts for plates, inspections, insurance renewals, and maintenance.
- **Vehicle Profiles** — Year/make/model/trim, nickname, driver, 17-character VIN (with ISO 3779 validation & tap-to-copy), odometer tracking, tire size, oil spec, fuel type, purchase info, and notes.
- **Registration & Insurance** — License plate & state badge, expiration countdowns, carrier, policy number, tap-to-call agent & roadside assistance numbers, and coverage notes.
- **Maintenance Schedules & Service Log** — Recurring schedules by mileage and/or months with starter presets, one-tap **Log** completion that updates both the schedule and vehicle odometer, and a full service history with lifetime and annual spend totals.
- **Document & Photo Attachments** — Attach insurance cards, registrations, service receipts, and PDFs via Photos, Camera, or Files, with quick-access cards right on each vehicle's Overview tab and a zoomable/PDF viewer.
- **Local Reminders** — Configurable local notifications 30 days, 7 days, and day-of for expirations and time-based maintenance.
- **iCloud Sync + JSON Backup** — Private CloudKit sync (`iCloud.com.bmannakee.Cars`) across iPhone and iPad, plus portable JSON export/import from Settings.
- **Sample Garage** — Starts with an empty garage; load or remove 4 realistic demo vehicles anytime from Settings or the empty state.

## Project Structure

- `project.yml` — XcodeGen project specification (`Cars.xcodeproj`).
- `CarsCore/` — Pure Swift 6 package containing all domain rules (`MaintenanceEvaluator`, `AttentionEngine`, `ReminderPlanner`, `VinValidator`, `GarageBackup`, `SampleGarage`), unit-tested via `swift test`.
- `App/` — SwiftUI views, SwiftData models, CloudKit container setup, notification adapter, and Nightpass-inspired theme.
- `Design/` — Vector app icon source (`cars-icon.svg`).

## Development

### Generate the Xcode project

```bash
xcodegen generate
```

### Run core logic tests

```bash
swift test --package-path CarsCore
```

### Install on iPhone & iPad

```bash
# Build Release and install on both paired devices ("Brian's iPhone" and "iPad (61)")
./scripts/install.sh

# Or target a single device by name or UDID
./scripts/install.sh "Brian's iPhone"
```

### Build for iOS Simulator

```bash
xcodebuild -project Cars.xcodeproj -scheme Cars -destination 'generic/platform=iOS Simulator' build
```

### CloudKit Setup Note

The app is configured for automatic signing with team `5TF9N64U4P` and private CloudKit container `iCloud.com.bmannakee.Cars`. When running on Simulator without an iCloud account signed in, `ModelContainerFactory` automatically falls back to on-device SwiftData storage.
