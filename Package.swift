// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SystemDataCleaner",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "SystemDataCleaner", targets: ["SystemDataCleaner"])
    ],
    targets: [
        .target(name: "CleanerCore"),
        .executableTarget(
            name: "SystemDataCleaner",
            dependencies: ["CleanerCore"],
            exclude: ["Info.plist"]
        ),
        .testTarget(
            name: "CleanerCoreTests",
            dependencies: ["CleanerCore"]
        )
    ]
)
