import PulsoCore
import SwiftUI

/// Punto de entrada. Solo compone la app: crea el controlador y monta la escena de la barra de menú.
@main
struct PulsoApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var controller = AppEnvironment.controller

    var body: some Scene {
        MenuBarExtra {
            PanelView()
                .environmentObject(controller)
        } label: {
            Image(nsImage: MenuBarIcon.image(active: controller.isActive))
                .accessibilityLabel(controller.isActive ? "Pulso activo" : "Pulso en pausa")
        }
        .menuBarExtraStyle(.window)
    }
}
