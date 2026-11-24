import PulsoCore

/// Raíz de composición: el único lugar donde se eligen las implementaciones reales.
@MainActor
enum AppEnvironment {
    static let controller = PresenceController(
        configuration: .standard,
        dependencies: .live
    )
}
