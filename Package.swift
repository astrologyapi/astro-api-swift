// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "astro-api-swift",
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
    ],
    targets: [
        .target(
            name: "AstrologyAPI",
            path: "Sources/AstrologyAPI"
        ),
        .testTarget(
            name: "AstrologyAPITests",
            dependencies: ["AstrologyAPI"],
            path: "Tests/AstrologyAPITests"
        ),
    ],
    swiftLanguageModes: [.v6]
)
