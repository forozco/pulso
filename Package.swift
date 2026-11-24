// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Pulso",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "Pulso", path: "Sources/Pulso")
    ]
)
