// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ToniPad",
    platforms: [
        .macOS(.v13)
    ],
    targets: [
        .executableTarget(
            name: "ToniPad",
            path: "Sources/ToniPad",
            exclude: ["Assets.xcassets"]
        ),
        .testTarget(
            name: "ToniPadTests",
            dependencies: ["ToniPad"],
            path: "Tests/ToniPadTests"
        )
    ]
)
