import PulsoCore
import SwiftUI

/// Estadísticas del día: toques dados y tiempo en verde.
struct StatsRow: View {
    @EnvironmentObject private var controller: PresenceController

    var body: some View {
        HStack(spacing: 8) {
            StatTile(title: "Toques hoy", value: "\(controller.stats.nudges)") {
                Image(systemName: "cursorarrow.motionlines")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
            }
            StatTile(title: controller.mode == .presence ? "En verde" : "Activo hoy", value: DurationText.short(controller.stats.activeSeconds)) {
                Circle()
                    .fill(controller.isActive ? Theme.mint : Color.gray)
                    .frame(width: 7, height: 7)
                    .shadow(color: controller.isActive ? Theme.mint : .clear, radius: 3)
            }
        }
    }
}

private struct StatTile<Icon: View>: View {
    let title: String
    let value: String
    @ViewBuilder let icon: Icon

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                icon
                Text(title)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            Text(value)
                .font(.system(size: 20, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .cardBackground()
    }
}
