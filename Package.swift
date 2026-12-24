// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "PJDockStudio",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "PJDockStudio", targets: ["PJDockStudio"])
    ],
    targets: [
        .executableTarget(
            name: "PJDockStudio",
            path: "Sources/PJDockStudio"
        ),
        .testTarget(
            name: "PJDockStudioTests",
            dependencies: ["PJDockStudio"],
            path: "Tests/PJDockStudioTests"
        )
    ]
)
