import PulsoCore
import SwiftUI

/// Botón principal: Pausar / Mantenerme en verde (o el texto del modo elegido). Atajo: barra espaciadora.
struct PrimaryActionButton: View {
    @EnvironmentObject private var controller: PresenceController

    var body: some View {
        Button { controller.toggle() } label: {
            // Cada modo es su propia etiqueta: se cruzan con un fundido en vez de deformarse.
            ZStack {
                if controller.isActive {
                    label("Pausar", systemImage: "pause.fill")
                } else {
                    label(controller.mode.startTitle, systemImage: "play.fill")
                        .id(controller.mode)
                }
            }
            .font(.system(size: 13, weight: .semibold))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 11)
            .animation(.modeChange, value: controller.isActive)
            .animation(.modeChange, value: controller.mode)
            .modifier(PrimaryButtonSurface(callToAction: !controller.isActive))
        }
        .modifier(PrimaryButtonStyle(callToAction: !controller.isActive))
        .keyboardShortcut(.space, modifiers: [])
    }

    private func label(_ title: String, systemImage: String) -> some View {
        HStack(spacing: 7) {
            Image(systemName: systemImage)
            Text(title)
        }
        .transition(.softSwap)
    }
}

/// macOS 26+: vidrio interactivo; tintado de verde cuando invita a activar (como `.glassProminent`).
/// Antes: la píldora de siempre.
private struct PrimaryButtonSurface: ViewModifier {
    let callToAction: Bool

    func body(content: Content) -> some View {
        if LiquidGlass.isAvailable {
            content
                .foregroundStyle(callToAction ? Color.white : Color.primary)
                .contentShape(Capsule())
                .glassControl(in: Capsule(), tint: callToAction ? Theme.green : nil, fallback: .clear)
                .animation(.modeChange, value: callToAction)
        } else {
            content
        }
    }
}

private struct PrimaryButtonStyle: ViewModifier {
    let callToAction: Bool

    func body(content: Content) -> some View {
        if LiquidGlass.isAvailable {
            content.buttonStyle(.plain)
        } else {
            content.buttonStyle(PillButtonStyle(prominent: callToAction))
        }
    }
}
