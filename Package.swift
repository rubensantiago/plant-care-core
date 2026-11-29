// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "PlantCareCore",
    platforms: [
        .macOS(.v12),
        .iOS(.v14)
    ],
    products: [
        .library(
            name: "PlantCareCore",
            targets: ["PlantCareCore"])
    ],
    dependencies: [],
    targets: [
        .target(
            name: "PlantCareCore",
            dependencies: []),
        .testTarget(
            name: "PlantCareCoreTests",
            dependencies: ["PlantCareCore"]),
        .executableTarget(
            name: "PlantCareCoreDemo",
            dependencies: ["PlantCareCore"]),
        .executableTarget(
            name: "PlantCareCoreWasm",
            dependencies: ["PlantCareCore"])
    ]
)
