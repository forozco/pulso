import SwiftUI

/// Punto de entrada. El icono y el panel de la barra los monta `AppDelegate`
/// (con una ventana propia, ver `MenuPanel`); aquí no hay ventanas de SwiftUI.
@main
struct PulsoApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        Settings { EmptyView() }
    }
}
