// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "AstrologyAPI",
    platforms: [
        .iOS(.v15),
        .macOS(.v12),
        .watchOS(.v8),
        .tvOS(.v15),
    ],
    products: [
        .library(
            name: "AstrologyAPI",
            targets: ["AstrologyAPI"]
        ),
        .executable(
            name: "AstrologyAPIQA",
            targets: ["AstrologyAPIQA"]
        ),
    ],
    targets: [
        .target(
            name: "AstrologyAPI",
            path: "Sources/AstrologyAPI"
        ),
        .executableTarget(
            name: "AstrologyAPIQA",
            dependencies: ["AstrologyAPI"],
            path: "Sources/AstrologyAPIQA"
        ),
        .testTarget(
            name: "AstrologyAPITests",
            dependencies: ["AstrologyAPI"],
            path: "Tests/AstrologyAPITests"
        ),
    ],
    swiftLanguageModes: [.v6]
)
