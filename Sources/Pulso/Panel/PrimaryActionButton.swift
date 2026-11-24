import PulsoCore
import SwiftUI

/// Botón principal: Pausar / Mantenerme en verde. Atajo: barra espaciadora.
struct PrimaryActionButton: View {
    @EnvironmentObject private var controller: PresenceController

    var body: some View {
        Button { controller.toggle() } label: {
            HStack(spacing: 7) {
                Image(systemName: controller.isActive ? "pause.fill" : "play.fill")
                    .contentTransition(.symbolEffect(.replace))
                Text(controller.isActive ? "Pausar" : "Mantenerme en verde")
            }
            .font(.system(size: 13, weight: .semibold))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 11)
        }
        .buttonStyle(PillButtonStyle(prominent: !controller.isActive))
        .keyboardShortcut(.space, modifiers: [])
    }
}
