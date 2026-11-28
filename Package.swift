// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MamCalCore",
    products: [.library(name: "MamCalCore", targets: ["MamCalCore"])],
    targets: [
        .target(name: "MamCalCore", path: "MamCal/Core", exclude: ["JournalStore.swift", "ScreenshotData.swift"]),
        .testTarget(name: "MamCalCoreTests", dependencies: ["MamCalCore"], path: "Tests/CoreTests")
    ]
)
