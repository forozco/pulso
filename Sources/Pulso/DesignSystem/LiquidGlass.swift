import SwiftUI

/// Liquid Glass (macOS 26 Tahoe o posterior) con respaldo para sistemas anteriores.
///
/// Los `#if compiler(>=6.2)` permiten compilar con SDKs viejos (p. ej. el CI en macOS 15),
/// donde estas APIs no existen; ahí siempre se usa el respaldo.
enum LiquidGlass {
    /// `true` si el sistema dibuja vidrio Liquid Glass.
    static var isAvailable: Bool {
        #if compiler(>=6.2)
        if #available(macOS 26.0, *) { return true }
        #endif
        return false
    }
}

extension View {
    /// Superficie de vidrio para controles: interactiva y, si se indica, tintada.
    /// Antes de macOS 26 se pinta `fallback` como fondo plano.
    @ViewBuilder
    func glassControl<S: Shape>(in shape: S, tint: Color?, fallback: Color) -> some View {
        #if compiler(>=6.2)
        if #available(macOS 26.0, *) {
            glassEffect(Glass.regular.tint(tint).interactive(), in: shape)
        } else {
            background(shape.fill(fallback))
        }
        #else
        background(shape.fill(fallback))
        #endif
    }

    /// Agrupa controles de vidrio cercanos para que el sistema los dibuje y anime como un conjunto.
    @ViewBuilder
    func glassGroup(spacing: CGFloat) -> some View {
        #if compiler(>=6.2)
        if #available(macOS 26.0, *) {
            GlassEffectContainer(spacing: spacing) { self }
        } else {
            self
        }
        #else
        self
        #endif
    }
}
