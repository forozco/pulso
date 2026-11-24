import PulsoCore
import SwiftUI

/// Aviso cuando falta el permiso de Accesibilidad (sin él no se puede mover el cursor).
struct PermissionBanner: View {
    @EnvironmentObject private var controller: PresenceController

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "hand.raised.fill")
                .foregroundStyle(.orange)
                .font(.system(size: 14))
            VStack(alignment: .leading, spacing: 6) {
                Text("Falta un permiso")
                    .font(.system(size: 12, weight: .semibold))
                Text("Para mover el cursor 1 px, activa Pulso en Ajustes › Privacidad › Accesibilidad.")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button("Abrir Ajustes") {
                    controller.requestAccessibility()
                    controller.openAccessibilitySettings()
                }
                .font(.system(size: 11, weight: .semibold))
                .buttonStyle(.link)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .cardBackground(fill: Color.orange.opacity(0.1), stroke: Color.orange.opacity(0.25))
        .transition(.opacity.combined(with: .move(edge: .top)))
    }
}
