import SwiftUI

/// Transición sutil para cambiar un contenido por otro: fundido con un leve desenfoque,
/// una escala mínima y un desplazamiento de pocos puntos (entra desde abajo, sale hacia arriba).
extension AnyTransition {
    static var softSwap: AnyTransition {
        .asymmetric(
            insertion: .modifier(active: SoftSwapModifier(progress: 1, offset: 3),
                                 identity: SoftSwapModifier(progress: 0, offset: 0)),
            removal: .modifier(active: SoftSwapModifier(progress: 1, offset: -3),
                               identity: SoftSwapModifier(progress: 0, offset: 0))
        )
    }
}

/// Curva compartida por los cambios de modo (pausar/reanudar).
extension Animation {
    static let modeChange = Animation.smooth(duration: 0.38)
}

private struct SoftSwapModifier: ViewModifier {
    /// 0 = visible, 1 = oculto.
    let progress: CGFloat
    let offset: CGFloat

    func body(content: Content) -> some View {
        content
            .opacity(1 - progress)
            .blur(radius: 3 * progress)
            .scaleEffect(1 - 0.04 * progress)
            .offset(y: offset)
    }
}
