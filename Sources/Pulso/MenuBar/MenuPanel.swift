import AppKit
import SwiftUI

/// Ventana propia del panel, en lugar de la que crea `MenuBarExtra`.
///
/// La ventana de `MenuBarExtra` trae su propio marco rectangular (borde, franja inferior y una
/// sombra cuadrada que no se puede quitar desde SwiftUI). Esta es una ventana sin marco y
/// transparente: solo se ve nuestro fondo redondeado, y la sombra del sistema sigue su silueta.
final class MenuPanel: NSPanel {
    /// Se llama cada vez que el panel se oculta (clic fuera, Esc, cambio de app…).
    var onHide: (() -> Void)?

    /// Borde superior al que queda pegado el panel cuando su contenido cambia de alto.
    private var anchorTop: CGFloat?

    init<Content: View>(cornerRadius: CGFloat, @ViewBuilder content: () -> Content) {
        super.init(
            contentRect: .zero,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: true
        )
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        level = .popUpMenu
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient, .ignoresCycle]
        isReleasedWhenClosed = false
        hidesOnDeactivate = false
        isMovable = false
        animationBehavior = .utilityWindow

        let hosting = NSHostingView(rootView: content())
        contentView = Self.makeContainer(hosting: hosting, cornerRadius: cornerRadius)
        setContentSize(hosting.fittingSize)
    }

    override var canBecomeKey: Bool { true }

    /// Separación entre la barra de menú y el panel. Los menús del sistema arrancan justo en el
    /// borde de la barra (medido: su filo de luz cae 1 pt bajo la barra, igual que el nuestro con 0).
    private static let gapBelowMenuBar: CGFloat = 0

    /// Muestra el panel colgando bajo `anchor`: el hueco del icono en la barra de menú
    /// (toda su altura), en coordenadas de pantalla. Como los menús nativos, queda alineado
    /// al borde izquierdo del icono y justo bajo la barra.
    func show(below anchor: NSRect) {
        let size = contentView?.fittingSize ?? frame.size
        let screen = NSScreen.screens.first { $0.frame.intersects(anchor) } ?? NSScreen.main
        let bounds = screen?.visibleFrame ?? .zero
        var x = anchor.minX
        x = min(max(x, bounds.minX + 8), bounds.maxX - size.width - 8)
        let top = anchor.minY - Self.gapBelowMenuBar
        anchorTop = top
        setFrame(NSRect(x: x, y: top - size.height, width: size.width, height: size.height), display: true)

        NSApp.activate()
        makeKeyAndOrderFront(nil)
        // La sombra se calcula a partir de lo que se dibujó: recalcularla ya con el fondo redondeado.
        DispatchQueue.main.async { [weak self] in self?.invalidateShadow() }
    }

    func hide() {
        guard isVisible else { return }
        orderOut(nil)
        onHide?()
    }

    /// Mantiene fijo el borde superior cuando el contenido crece o se encoge (p. ej. el aviso de permisos).
    override func setFrame(_ frameRect: NSRect, display flag: Bool) {
        var rect = frameRect
        if let anchorTop { rect.origin.y = anchorTop - rect.height }
        super.setFrame(rect, display: flag)
        invalidateShadow()
    }

    override func resignKey() {
        super.resignKey()
        hide()
    }

    override func cancelOperation(_ sender: Any?) {
        hide()
    }

    /// Fondo del panel con el contenido encima.
    /// - macOS 26+: vidrio Liquid Glass del sistema (`NSGlassEffectView`), como los menús de Tahoe.
    /// - Antes: material de menú recortado con esquinas continuas.
    private static func makeContainer(hosting: NSView, cornerRadius: CGFloat) -> NSView {
        // Contenedor transparente: el vidrio no debe ser el contentView directo de la ventana,
        // porque entonces AppKit le pone un fondo rectangular (las esquinas negras).
        let container = NSView()
        container.wantsLayer = true
        container.layer?.backgroundColor = .clear
        // Recorta todo a la silueta redondeada: nada rectangular puede asomar por las esquinas
        // y la sombra de la ventana sigue esa forma.
        container.layer?.cornerRadius = cornerRadius
        container.layer?.cornerCurve = .continuous
        container.layer?.masksToBounds = true

        var layers: [NSView] = []
        #if compiler(>=6.2)
        if #available(macOS 26.0, *) {
            let glass = NSGlassEffectView()
            glass.cornerRadius = cornerRadius
            // Vidrio normal, como los menús nativos: se percibe el fondo sin que se lea lo de atrás.
            glass.style = .regular
            glass.contentView = hosting
            layers = [glass]
        }
        #endif
        if layers.isEmpty {
            layers = [makeMenuMaterial(cornerRadius: cornerRadius), hosting]
        }
        for view in layers {
            view.translatesAutoresizingMaskIntoConstraints = false
            container.addSubview(view)
            NSLayoutConstraint.activate([
                view.leadingAnchor.constraint(equalTo: container.leadingAnchor),
                view.trailingAnchor.constraint(equalTo: container.trailingAnchor),
                view.topAnchor.constraint(equalTo: container.topAnchor),
                view.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            ])
        }
        return container
    }

    /// Material de menú del sistema recortado con esquinas continuas (macOS 14–15).
    private static func makeMenuMaterial(cornerRadius r: CGFloat) -> NSView {
        let effect = NSVisualEffectView()
        effect.material = .menu
        effect.blendingMode = .behindWindow
        effect.state = .active
        let edge = r * 2 + 1
        let mask = NSImage(size: NSSize(width: edge, height: edge), flipped: false) { rect in
            NSColor.black.setFill()
            NSBezierPath(roundedRect: rect, xRadius: r, yRadius: r).fill()
            return true
        }
        mask.capInsets = NSEdgeInsets(top: r, left: r, bottom: r, right: r)
        mask.resizingMode = .stretch
        effect.maskImage = mask
        return effect
    }
}
