import PulsoCore
import SwiftUI

/// Cabecera: emblema con halo que "late" mientras está activo, nombre y estado.
///
/// Al pausar/reanudar todo cambia con un fundido limpio: el emblema cruza sus dos fondos,
/// el símbolo y la línea de estado de cada modo son vistas distintas que entran y salen.
struct HeroView: View {
    @EnvironmentObject private var controller: PresenceController

    private static let modeChange = Animation.easeInOut(duration: 0.28)
    private static let swap = AnyTransition.opacity.combined(with: .scale(scale: 0.85))

    var body: some View {
        VStack(spacing: 10) {
            emblem
            VStack(spacing: 3) {
                Text("Pulso")
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                ZStack {
                    Text(statusLine)
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        // Solo para la cuenta regresiva ("quedan 1 h 29 min"), dentro del mismo modo.
                        .contentTransition(.numericText(countsDown: true))
                        .id(controller.isActive)
                        .transition(.opacity)
                }
            }
        }
        .animation(Self.modeChange, value: controller.isActive)
    }

    private var emblem: some View {
        ZStack {
            // El halo late siempre; solo se enciende o apaga su opacidad, así no "salta" al cambiar.
            Circle()
                .fill(Theme.green.opacity(0.45))
                .frame(width: 84, height: 84)
                .blur(radius: 18)
                .phaseAnimator([false, true]) { halo, grown in
                    halo.scaleEffect(grown ? 1.12 : 0.9)
                } animation: { _ in .easeInOut(duration: 2.4) }
                .opacity(controller.isActive ? 1 : 0)

            ZStack {
                Circle().fill(gradient([Color.gray.opacity(0.55), Color.gray.opacity(0.3)]))
                Circle()
                    .fill(gradient([Theme.mint, Theme.green, Theme.deep]))
                    .opacity(controller.isActive ? 1 : 0)
            }
            .overlay(Circle().strokeBorder(.white.opacity(0.22), lineWidth: 1))
            .frame(width: 68, height: 68)
            .shadow(color: .black.opacity(0.25), radius: 8, y: 4)

            ZStack {
                if controller.isActive {
                    symbol("waveform.path.ecg")
                        .symbolEffect(.bounce, value: controller.stats.nudges)
                        .transition(Self.swap)
                } else {
                    symbol("moon.zzz.fill")
                        .transition(Self.swap)
                }
            }
        }
        .frame(height: 84)
    }

    private func symbol(_ name: String) -> some View {
        Image(systemName: name)
            .font(.system(size: 28, weight: .semibold))
            .foregroundStyle(.white)
    }

    private func gradient(_ colors: [Color]) -> LinearGradient {
        LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    private var statusLine: String {
        guard controller.isActive else { return "En pausa · Teams te pone Ausente a los 5 min" }
        guard let left = controller.remaining else { return "Te mantengo en verde" }
        return "En verde · quedan \(DurationText.short(left, showSeconds: left < 60))"
    }
}
