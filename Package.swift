// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Pulso",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "Pulso", targets: ["Pulso"]),
    ],
    targets: [
        // Lógica de negocio y adaptadores del sistema. Sin SwiftUI: se puede probar de forma aislada.
        .target(
            name: "PulsoCore",
            path: "Sources/PulsoCore"
        ),
        // Interfaz (SwiftUI MenuBarExtra). Solo presenta el estado del núcleo.
        .executableTarget(
            name: "Pulso",
            dependencies: ["PulsoCore"],
            path: "Sources/Pulso"
        ),
        .testTarget(
            name: "PulsoCoreTests",
            dependencies: ["PulsoCore"],
            path: "Tests/PulsoCoreTests"
        ),
    ]
)
