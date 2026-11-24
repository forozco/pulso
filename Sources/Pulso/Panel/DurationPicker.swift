import PulsoCore
import SwiftUI

/// Selector de duración: ∞, 1 h, 2 h, 4 h y "hasta HH:00" (clic derecho para cambiar la hora).
struct DurationPicker: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Durante cuánto tiempo")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.secondary)
            HStack(spacing: 6) {
                ForEach(KeepDuration.allCases) { DurationChip(duration: $0) }
            }
        }
    }
}

private struct DurationChip: View {
    @EnvironmentObject private var controller: PresenceController
    @StateObject private var hover = HoverState()
    let duration: KeepDuration

    private var isEndOfDay: Bool { duration == .untilEndOfDay }
    private var isSelected: Bool { controller.isActive && controller.duration == duration }
    private var isEnabled: Bool { controller.isAvailable(duration) }

    var body: some View {
        Button { controller.start(duration) } label: {
            label
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .padding(.horizontal, isEndOfDay ? 10 : 0)
                .frame(maxWidth: isEndOfDay ? nil : .infinity, minHeight: 30)
                .fixedSize(horizontal: isEndOfDay, vertical: false)
                .foregroundStyle(isSelected ? Theme.onAccent : Color.primary)
                .background(RoundedRectangle(cornerRadius: Theme.chipRadius, style: .continuous).fill(fill))
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.chipRadius, style: .continuous)
                        .strokeBorder(isSelected ? Color.clear : Theme.stroke)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.4)
        .onHover { hover.isHovering = $0 }
        .help(helpText)
        .contextMenu {
            if isEndOfDay {
                Picker("Terminar a las", selection: $controller.endHour) {
                    ForEach(14...23, id: \.self) { Text(DurationText.hour($0)).tag($0) }
                }
            }
        }
    }

    private var fill: AnyShapeStyle {
        if isSelected { return AnyShapeStyle(Theme.mint) }
        return AnyShapeStyle(hover.isHovering ? Theme.cardHover : Theme.card)
    }

    @ViewBuilder private var label: some View {
        switch duration {
        case .forever: Text("∞").font(.system(size: 15, weight: .semibold))
        case .oneHour: Text("1 h")
        case .twoHours: Text("2 h")
        case .fourHours: Text("4 h")
        case .untilEndOfDay:
            HStack(spacing: 4) {
                Image(systemName: "sunset.fill").font(.system(size: 10))
                Text(DurationText.hour(controller.endHour)).fixedSize()
            }
        }
    }

    private var helpText: String {
        switch duration {
        case .forever: return "Sin límite"
        case .oneHour: return "Durante 1 hora"
        case .twoHours: return "Durante 2 horas"
        case .fourHours: return "Durante 4 horas"
        case .untilEndOfDay: return "Hasta el fin de tu jornada · clic derecho para cambiar la hora"
        }
    }
}
