import AppKit
import Combine
import PulsoCore
import SwiftUI

/// Icono de la barra de menú y el panel que abre.
@MainActor
final class StatusItemController: NSObject {
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let panel: MenuPanel
    private var outsideClickMonitor: Any?
    private var cancellables = Set<AnyCancellable>()

    init(controller: PresenceController) {
        panel = MenuPanel(cornerRadius: Theme.panelCornerRadius) {
            PanelView().environmentObject(controller)
        }
        super.init()

        if let button = statusItem.button {
            button.target = self
            button.action = #selector(togglePanel)
            // Como los menús del sistema: se abre al presionar, no al soltar.
            button.sendAction(on: [.leftMouseDown, .rightMouseDown])
        }
        panel.onHide = { [weak self] in self?.panelDidHide() }

        controller.$isActive
            .receive(on: RunLoop.main)
            .sink { [weak self] active in
                guard let button = self?.statusItem.button else { return }
                button.image = MenuBarIcon.image(active: active)
                button.setAccessibilityLabel(active ? "Pulso activo" : "Pulso en pausa")
            }
            .store(in: &cancellables)
    }

    @objc private func togglePanel() {
        if panel.isVisible {
            panel.hide()
        } else {
            showPanel()
        }
    }

    private func showPanel() {
        guard let button = statusItem.button, let window = button.window else { return }
        // La ventana del icono ocupa toda la altura de la barra (el botón es más bajo),
        // así el panel queda a la misma altura que los demás menús.
        panel.show(below: window.frame)
        // El botón se des-resalta solo al soltar el clic; volver a resaltarlo después,
        // en el modo normal del run loop (que no corre mientras se sigue el clic).
        button.highlight(true)
        RunLoop.main.perform(inModes: [.default]) { [weak self] in
            MainActor.assumeIsolated {
                guard let self, self.panel.isVisible else { return }
                self.statusItem.button?.highlight(true)
            }
        }
        // Clic en cualquier otra app o en el escritorio: cerrar, como un menú.
        outsideClickMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            MainActor.assumeIsolated { self?.panel.hide() }
        }
    }

    private func panelDidHide() {
        statusItem.button?.highlight(false)
        if let outsideClickMonitor {
            NSEvent.removeMonitor(outsideClickMonitor)
        }
        outsideClickMonitor = nil
    }
}
