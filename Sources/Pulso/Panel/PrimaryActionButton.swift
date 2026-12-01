import PulsoCore
import SwiftUI

/// Botón principal: Pausar / Mantenerme en verde. Atajo: barra espaciadora.
struct PrimaryActionButton: View {
    @EnvironmentObject private var controller: PresenceController

    var body: some View {
        Button { controller.toggle() } label: {
            // Cada modo es su propia etiqueta: se cruzan con un fundido en vez de deformarse.
            ZStack {
                if controller.isActive {
                    label("Pausar", systemImage: "pause.fill")
                } else {
                    label("Mantenerme en verde", systemImage: "play.fill")
                }
            }
            .font(.system(size: 13, weight: .semibold))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 11)
            .animation(.easeInOut(duration: 0.28), value: controller.isActive)
        }
        .buttonStyle(PillButtonStyle(prominent: !controller.isActive))
        .keyboardShortcut(.space, modifiers: [])
    }

    private func label(_ title: String, systemImage: String) -> some View {
        HStack(spacing: 7) {
            Image(systemName: systemImage)
            Text(title)
        }
        .transition(.opacity.combined(with: .scale(scale: 0.92)))
    }
}
