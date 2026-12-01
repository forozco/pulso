import SwiftUI

extension View {
    /// Fondo de módulo redondeado, sin borde (estilo Centro de control).
    func cardBackground(fill: Color = Theme.card) -> some View {
        background(RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous).fill(fill))
    }
}
