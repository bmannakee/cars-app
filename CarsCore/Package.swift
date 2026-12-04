// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "CarsCore",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(name: "CarsCore", targets: ["CarsCore"])
    ],
    targets: [
        .target(
            name: "CarsCore",
            path: "Sources/CarsCore"
        ),
        .testTarget(
            name: "CarsCoreTests",
            dependencies: ["CarsCore"],
            path: "Tests/CarsCoreTests"
        )
    ]
)
