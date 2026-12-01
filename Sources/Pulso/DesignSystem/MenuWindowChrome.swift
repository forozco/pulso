import AppKit
import SwiftUI

extension View {
    /// Da al panel el aspecto de un menú nativo de la barra de macOS:
    /// - macOS 26 o posterior: vidrio del sistema (`NSGlassEffectView`), igual que los menús de Tahoe.
    /// - macOS 14–15: material de menú (`NSVisualEffectView.Material.menu`) con esquinas redondeadas.
    /// Además oculta el fondo y el borde rectangulares que `MenuBarExtra` pone por defecto.
    func nativeMenuWindowChrome(cornerRadius: CGFloat = Theme.panelCornerRadius) -> some View {
        background(NativeMenuBackground(cornerRadius: cornerRadius))
    }
}

/// Fondo nativo del panel. También configura la ventana que lo contiene.
private struct NativeMenuBackground: NSViewRepresentable {
    let cornerRadius: CGFloat

    func makeNSView(context: Context) -> NSView {
        let background = Self.makeMaterialView(cornerRadius: cornerRadius)
        let container = WindowConfiguringView(cornerRadius: cornerRadius)
        background.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(background)
        NSLayoutConstraint.activate([
            background.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            background.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            background.topAnchor.constraint(equalTo: container.topAnchor),
            background.bottomAnchor.constraint(equalTo: container.bottomAnchor),
        ])
        return container
    }

    func updateNSView(_ nsView: NSView, context: Context) {}

    private static func makeMaterialView(cornerRadius: CGFloat) -> NSView {
        #if compiler(>=6.2)
        if #available(macOS 26.0, *) {
            let glass = NSGlassEffectView()
            glass.cornerRadius = cornerRadius
            glass.identifier = WindowConfiguringView.ownBackgroundID
            return glass
        }
        #endif
        let effect = NSVisualEffectView()
        effect.material = .menu
        effect.blendingMode = .behindWindow
        effect.state = .active
        effect.maskImage = roundedMask(cornerRadius: cornerRadius)
        effect.identifier = WindowConfiguringView.ownBackgroundID
        return effect
    }

    /// Máscara estirable con esquinas redondeadas (técnica que usan los menús de AppKit).
    private static func roundedMask(cornerRadius r: CGFloat) -> NSImage {
        let edge = r * 2 + 1
        let image = NSImage(size: NSSize(width: edge, height: edge), flipped: false) { rect in
            NSColor.black.setFill()
            NSBezierPath(roundedRect: rect, xRadius: r, yRadius: r).fill()
            return true
        }
        image.capInsets = NSEdgeInsets(top: r, left: r, bottom: r, right: r)
        image.resizingMode = .stretch
        return image
    }
}

/// Al entrar en la ventana: la vuelve transparente, oculta el fondo/borde que pone el sistema
/// y deja que la sombra siga la silueta redondeada de nuestro fondo.
private final class WindowConfiguringView: NSView {
    static let ownBackgroundID = NSUserInterfaceItemIdentifier("pulso.panel.background")
    private let cornerRadius: CGFloat

    init(cornerRadius: CGFloat) {
        self.cornerRadius = cornerRadius
        super.init(frame: .zero)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) no se usa") }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        configureWindow()
    }

    override func layout() {
        super.layout()
        configureWindow()
    }

    private func configureWindow() {
        guard let window else { return }
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = true

        if let frameView = window.contentView?.superview {
            hideSystemBackgrounds(in: frameView)
            // Por si el sistema dibuja algo directamente en el marco: recortarlo a la misma forma.
            frameView.wantsLayer = true
            if let layer = frameView.layer, layer.cornerRadius != cornerRadius {
                layer.cornerRadius = cornerRadius
                layer.cornerCurve = .continuous
                layer.masksToBounds = true
                layer.borderWidth = 0
            }
        }
        window.invalidateShadow()
    }

    /// Oculta los materiales que `MenuBarExtra` añade (rectangulares, con borde), pero no el nuestro.
    private func hideSystemBackgrounds(in view: NSView) {
        for subview in view.subviews {
            if subview.identifier == Self.ownBackgroundID { continue }
            if subview is NSVisualEffectView || Self.isGlassView(subview) {
                subview.isHidden = true
                continue
            }
            hideSystemBackgrounds(in: subview)
        }
    }

    private static func isGlassView(_ view: NSView) -> Bool {
        #if compiler(>=6.2)
        if #available(macOS 26.0, *) { return view is NSGlassEffectView }
        #endif
        return false
    }
}
