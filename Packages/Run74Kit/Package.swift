// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Run74Kit",
    platforms: [.iOS("27.0"), .watchOS("27.0"), .macOS(.v15)],
    products: [
        .library(name: "RunningCore", targets: ["RunningCore"]),
        .library(name: "DataStore", targets: ["DataStore"])
    ],
    targets: [
        .target(name: "RunningCore"),
        .target(name: "DataStore", dependencies: ["RunningCore"]),
        .executableTarget(name: "StoreBenchmark", dependencies: ["RunningCore", "DataStore"]),
        .testTarget(name: "RunningCoreTests", dependencies: ["RunningCore"]),
        .testTarget(name: "DataStoreTests", dependencies: ["DataStore", "RunningCore"])
    ]
)
