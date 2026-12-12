// swift-tools-version:6.1

import PackageDescription

let package = Package(
    name: "Table",
    platforms: [.macOS(.v11), .iOS(.v14), .tvOS(.v14), .watchOS(.v7)],
    products: [
        .library(name: "Table", targets: ["Table"]),
        .library(name: "TableLogging", targets: ["TableLogging"]),
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-log.git", from: "1.11.0"),
    ],
    targets: [
        .target(name: "Table"),
        .target(name: "TableLogging", dependencies: [
            "Table", .product(name: "Logging", package: "swift-log"),
        ]),
        .executableTarget(name: "TableDemo", dependencies: ["Table"], path: "Examples/TableDemo"),
        .testTarget(name: "TableTests", dependencies: ["Table"]),
        .testTarget(name: "TableLoggingTests", dependencies: [
            "TableLogging", .product(name: "Logging", package: "swift-log"),
        ]),
    ]
)
