// swift-tools-version: 5.9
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
        )
    ]
)
