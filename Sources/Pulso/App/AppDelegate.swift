import AppKit
import PulsoCore

/// Engancha el ciclo de vida de la app con el controlador y monta el icono de la barra.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: StatusItemController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = StatusItemController(controller: AppEnvironment.controller)
        AppEnvironment.controller.launch()
    }

    func applicationWillTerminate(_ notification: Notification) {
        AppEnvironment.controller.shutdown()
    }
}
