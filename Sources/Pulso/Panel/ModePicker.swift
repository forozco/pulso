import PulsoCore
import SwiftUI

/// Selector de modo: Presencia, Mac despierta o Pantalla encendida.
/// Debajo, una línea explica qué hace el modo elegido.
struct ModePicker: View {
    @EnvironmentObject private var controller: PresenceController

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Modo")
                .font(Theme.sectionHeader)
                .foregroundStyle(.secondary)
            HStack(spacing: 6) {
                ForEach(KeepMode.allCases) { ModeChip(mode: $0) }
            }
            .glassGroup(spacing: 6)
            ZStack(alignment: .topLeading) {
                Text(controller.mode.summary)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .id(controller.mode)
                    .transition(.softSwap)
            }
            .animation(.modeChange, value: controller.mode)
        }
    }
}

private struct ModeChip: View {
    @EnvironmentObject private var controller: PresenceController
    @StateObject private var hover = HoverState()
    let mode: KeepMode

    private var isSelected: Bool { controller.mode == mode }
    private var isLit: Bool { isSelected && controller.isActive }

    var body: some View {
        Button { controller.select(mode) } label: {
            VStack(spacing: 4) {
                Image(systemName: mode.symbol)
                    .font(.system(size: 14, weight: .semibold))
                Text(mode.shortTitle)
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity, minHeight: 50)
            .foregroundStyle(textColor)
            .contentShape(Rectangle())
            .glassControl(
                in: RoundedRectangle(cornerRadius: Theme.chipRadius, style: .continuous),
                tint: tint,
                fallback: fill
            )
            .animation(.modeChange, value: isSelected)
            .animation(.modeChange, value: isLit)
        }
        .buttonStyle(.plain)
        .onHover { hover.isHovering = $0 }
        .help(mode.title)
    }

    private var tint: Color? {
        if isLit { return Theme.green }
        return isSelected ? Color.primary.opacity(0.25) : nil
    }

    /// Respaldo sin vidrio (macOS 14–15).
    private var fill: Color {
        if isLit { return Theme.mint }
        if isSelected { return Theme.cardHover }
        return hover.isHovering ? Theme.cardHover : Theme.card
    }

    private var textColor: Color {
        guard isLit else { return .primary }
        return LiquidGlass.isAvailable ? .white : Theme.onAccent
    }
}

/// Textos e iconos de cada modo (solo presentación).
extension KeepMode {
    var title: String {
        switch self {
        case .presence: return "Presencia"
        case .keepAwake: return "Mac despierta"
        case .keepDisplayAwake: return "Pantalla encendida"
        }
    }

    var shortTitle: String {
        switch self {
        case .presence: return "Presencia"
        case .keepAwake: return "Mac"
        case .keepDisplayAwake: return "Pantalla"
        }
    }

    var symbol: String {
        switch self {
        case .presence: return "waveform.path.ecg"
        case .keepAwake: return "cpu"
        case .keepDisplayAwake: return "display"
        }
    }

    var summary: String {
        switch self {
        case .presence:
            return "Mueve el cursor 1 px y deja la pantalla encendida. Te mantiene en verde en Teams y Slack."
        case .keepAwake:
            return "La Mac no se duerme, pero los monitores sí se apagan. Para agentes de IA, SSH y escritorio remoto."
        case .keepDisplayAwake:
            return "La pantalla no se apaga y no mueve el cursor. Para agentes que usan la interfaz gráfica."
        }
    }

    /// Línea de estado del encabezado mientras está activo sin límite de tiempo.
    var activeStatus: String {
        switch self {
        case .presence: return "Te mantengo en verde"
        case .keepAwake: return "La Mac sigue despierta"
        case .keepDisplayAwake: return "Pantalla siempre encendida"
        }
    }

    /// Prefijo de la cuenta regresiva: "En verde · quedan 1 h".
    var countdownPrefix: String {
        switch self {
        case .presence: return "En verde"
        case .keepAwake: return "Despierta"
        case .keepDisplayAwake: return "Encendida"
        }
    }

    var startTitle: String {
        switch self {
        case .presence: return "Mantenerme en verde"
        case .keepAwake: return "Mantener la Mac despierta"
        case .keepDisplayAwake: return "Mantener la pantalla encendida"
        }
    }
}
