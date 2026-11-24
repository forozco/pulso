import PulsoCore
import SwiftUI

/// Cabecera: emblema con halo que "late" mientras está activo, nombre y estado.
struct HeroView: View {
    @EnvironmentObject private var controller: PresenceController

    var body: some View {
        VStack(spacing: 10) {
            emblem
            VStack(spacing: 3) {
                Text("Pulso")
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                Text(statusLine)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .contentTransition(.numericText())
            }
        }
    }

    private var emblem: some View {
        ZStack {
            Circle()
                .fill(Theme.green.opacity(controller.isActive ? 0.45 : 0))
                .frame(width: 84, height: 84)
                .blur(radius: 18)
                .phaseAnimator([false, true]) { halo, grown in
                    halo.scaleEffect(grown ? 1.12 : 0.9)
                } animation: { _ in .easeInOut(duration: 2.4) }

            Circle()
                .fill(LinearGradient(colors: gradient, startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(Circle().strokeBorder(.white.opacity(0.22), lineWidth: 1))
                .frame(width: 68, height: 68)
                .shadow(color: .black.opacity(0.25), radius: 8, y: 4)

            Image(systemName: controller.isActive ? "waveform.path.ecg" : "moon.zzz.fill")
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(.white)
                .contentTransition(.symbolEffect(.replace))
                .symbolEffect(.bounce, value: controller.stats.nudges)
        }
        .frame(height: 84)
    }

    private var gradient: [Color] {
        controller.isActive
            ? [Theme.mint, Theme.green, Theme.deep]
            : [Color.gray.opacity(0.55), Color.gray.opacity(0.3)]
    }

    private var statusLine: String {
        guard controller.isActive else { return "En pausa · Teams te pone Ausente a los 5 min" }
        guard let left = controller.remaining else { return "Te mantengo en verde" }
        return "En verde · quedan \(DurationText.short(left, showSeconds: left < 60))"
    }
}
