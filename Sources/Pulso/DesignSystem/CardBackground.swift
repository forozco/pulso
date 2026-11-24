import SwiftUI

extension View {
    /// Fondo de tarjeta redondeada con borde sutil.
    func cardBackground(fill: Color = Theme.card, stroke: Color = Theme.stroke) -> some View {
        background(RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous).fill(fill))
            .overlay(RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous).strokeBorder(stroke))
    }
}
