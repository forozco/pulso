import AppKit
import SwiftUI

extension View {
    /// Da a la ventana del `MenuBarExtra` el aspecto de un menú nativo de la barra:
    /// esquinas redondeadas continuas, sin el borde rectangular ni la franja clara inferior,
    /// conservando el material translúcido y la sombra del sistema.
    func nativeMenuWindowChrome(cornerRadius: CGFloat = Theme.panelCornerRadius) -> some View {
        background(MenuWindowConfigurator(cornerRadius: cornerRadius))
            .overlay(
                // Filo de luz sutil, como el de los paneles de vidrio del sistema.
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.12), lineWidth: 0.5)
                    .allowsHitTesting(false)
            )
    }
}

/// Vista invisible que, al entrar en la ventana, la vuelve transparente y recorta
/// su contenido (incluido el material del sistema) con esquinas redondeadas.
private struct MenuWindowConfigurator: NSViewRepresentable {
    let cornerRadius: CGFloat

    func makeNSView(context: Context) -> ConfiguringView {
        ConfiguringView(cornerRadius: cornerRadius)
    }

    func updateNSView(_ nsView: ConfiguringView, context: Context) {
        nsView.cornerRadius = cornerRadius
        nsView.applyToWindow()
    }

    final class ConfiguringView: NSView {
        var cornerRadius: CGFloat

        init(cornerRadius: CGFloat) {
            self.cornerRadius = cornerRadius
            super.init(frame: .zero)
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) { fatalError("init(coder:) no se usa") }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            applyToWindow()
        }

        override func layout() {
            super.layout()
            applyToWindow()
        }

        func applyToWindow() {
            guard let window else { return }
            window.isOpaque = false
            window.backgroundColor = .clear
            window.hasShadow = true

            // El contenido y su contenedor (donde macOS dibuja el material y el borde).
            let layers = [window.contentView, window.contentView?.superview].compactMap { $0 }
            for view in layers {
                view.wantsLayer = true
                guard let layer = view.layer else { continue }
                if layer.cornerRadius != cornerRadius {
                    layer.cornerRadius = cornerRadius
                    layer.cornerCurve = .continuous
                    layer.masksToBounds = true
                    layer.borderWidth = 0
                }
            }
            // La sombra se recalcula con la nueva silueta redondeada.
            window.invalidateShadow()
        }
    }
}
