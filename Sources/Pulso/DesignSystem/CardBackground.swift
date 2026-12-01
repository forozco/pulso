import SwiftUI

extension View {
    /// Fondo de módulo redondeado.
    /// - Con Liquid Glass: relleno ligero (~7 %) y un filo fino, sin tapar el vidrio del panel.
    /// - Antes: relleno sutil sin borde (estilo Centro de control).
    func cardBackground(fill: Color = Theme.card) -> some View {
        let shape = RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous)
        return background {
            if LiquidGlass.isAvailable {
                shape
                    .fill(fill)
                    .overlay(shape.strokeBorder(Color.primary.opacity(0.10), lineWidth: 0.5))
            } else {
                shape.fill(fill)
            }
        }
    }
}
