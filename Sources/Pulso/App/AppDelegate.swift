import AppKit
import PulsoCore

/// Engancha el ciclo de vida de la app con el controlador.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        AppEnvironment.controller.launch()
    }

    func applicationWillTerminate(_ notification: Notification) {
        AppEnvironment.controller.shutdown()
    }
}
