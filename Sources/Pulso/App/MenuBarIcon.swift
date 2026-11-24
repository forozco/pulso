import AppKit

/// Icono de la barra de menú: latido verde cuando está activo; en pausa, monocromo
/// (plantilla, sigue el tema claro/oscuro de la barra).
enum MenuBarIcon {
    private static let symbolName = "waveform.path.ecg"
    private static let activeColor = NSColor(red: 0.30, green: 0.85, blue: 0.55, alpha: 1)

    static func image(active: Bool) -> NSImage {
        let base = NSImage.SymbolConfiguration(pointSize: 14, weight: .semibold)
        let config = active ? base.applying(.init(paletteColors: [activeColor])) : base
        let image = NSImage(systemSymbolName: symbolName, accessibilityDescription: nil)?
            .withSymbolConfiguration(config) ?? NSImage()
        image.isTemplate = !active
        return image
    }
}
