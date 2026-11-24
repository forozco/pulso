import AppKit
import SwiftUI

@main
struct PulsoApp: App {
    @StateObject private var keeper = Keeper()

    var body: some Scene {
        MenuBarExtra {
            PanelView()
                .environmentObject(keeper)
        } label: {
            Image(nsImage: Self.menuBarIcon(active: keeper.isActive))
                .accessibilityLabel(keeper.isActive ? "Pulso activo" : "Pulso en pausa")
        }
        .menuBarExtraStyle(.window)
    }

    /// Latido verde cuando está activo; en pausa, monocromo (sigue el tema de la barra).
    static func menuBarIcon(active: Bool) -> NSImage {
        let base = NSImage.SymbolConfiguration(pointSize: 14, weight: .semibold)
        let config = active
            ? base.applying(.init(paletteColors: [NSColor(red: 0.30, green: 0.85, blue: 0.55, alpha: 1)]))
            : base
        let image = NSImage(systemSymbolName: "waveform.path.ecg", accessibilityDescription: nil)?
            .withSymbolConfiguration(config) ?? NSImage()
        image.isTemplate = !active
        return image
    }
}
