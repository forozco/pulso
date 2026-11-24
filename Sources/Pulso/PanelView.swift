import AppKit
import SwiftUI

/// Estado de hover sin `@State` (las Command Line Tools no traen el plugin de macros de SwiftUI).
final class HoverState: ObservableObject {
    @Published var on = false
}

enum Theme {
    static let mint = Color(red: 0.42, green: 0.93, blue: 0.68)
    static let green = Color(red: 0.16, green: 0.72, blue: 0.47)
    static let deep = Color(red: 0.07, green: 0.45, blue: 0.32)
    static let card = Color.primary.opacity(0.06)
    static let stroke = Color.primary.opacity(0.08)
}

struct PanelView: View {
    @EnvironmentObject private var k: Keeper

    var body: some View {
        VStack(spacing: 16) {
            Hero()
            PrimaryButton()
            if !k.hasAccessibility { PermissionCard() }
            DurationPicker()
            StatsRow()
            Footer()
        }
        .padding(.horizontal, 18)
        .padding(.top, 22)
        .padding(.bottom, 14)
        .frame(width: 300)
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: k.isActive)
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: k.hasAccessibility)
    }
}

// MARK: - Cabecera

private struct Hero: View {
    @EnvironmentObject private var k: Keeper

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                // Halo que "respira" mientras está activo
                Circle()
                    .fill(Theme.green.opacity(k.isActive ? 0.45 : 0))
                    .frame(width: 84, height: 84)
                    .blur(radius: 18)
                    .phaseAnimator([false, true]) { halo, grown in
                        halo.scaleEffect(grown ? 1.12 : 0.9)
                    } animation: { _ in .easeInOut(duration: 2.4) }

                Circle()
                    .fill(
                        LinearGradient(
                            colors: k.isActive ? [Theme.mint, Theme.green, Theme.deep]
                                               : [Color.gray.opacity(0.55), Color.gray.opacity(0.3)],
                            startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .overlay(Circle().strokeBorder(.white.opacity(0.22), lineWidth: 1))
                    .frame(width: 68, height: 68)
                    .shadow(color: .black.opacity(0.25), radius: 8, y: 4)

                Image(systemName: k.isActive ? "waveform.path.ecg" : "moon.zzz.fill")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(.white)
                    .contentTransition(.symbolEffect(.replace))
                    .symbolEffect(.bounce, value: k.nudgesToday)
            }
            .frame(height: 84)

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

    private var statusLine: String {
        guard k.isActive else { return "En pausa · Teams te pone Ausente a los 5 min" }
        guard let left = k.remaining else { return "Te mantengo en verde" }
        return "En verde · quedan \(Format.duration(left, seconds: left < 60))"
    }
}

// MARK: - Botón principal

private struct PrimaryButton: View {
    @EnvironmentObject private var k: Keeper

    var body: some View {
        Button(action: k.toggle) {
            HStack(spacing: 7) {
                Image(systemName: k.isActive ? "pause.fill" : "play.fill")
                    .contentTransition(.symbolEffect(.replace))
                Text(k.isActive ? "Pausar" : "Mantenerme en verde")
            }
            .font(.system(size: 13, weight: .semibold))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 11)
        }
        .buttonStyle(PillButtonStyle(prominent: !k.isActive))
        .keyboardShortcut(.space, modifiers: [])
    }
}

struct PillButtonStyle: ButtonStyle {
    var prominent = false

    func makeBody(configuration: Configuration) -> some View {
        PillBody(configuration: configuration, prominent: prominent)
    }

    private struct PillBody: View {
        let configuration: ButtonStyleConfiguration
        let prominent: Bool
        @StateObject private var hover = HoverState()

        var body: some View {
            configuration.label
                .foregroundStyle(prominent ? Color.black.opacity(0.85) : Color.primary)
                .background(
                    Capsule().fill(prominent ? AnyShapeStyle(Theme.mint)
                                             : AnyShapeStyle(Color.primary.opacity(hover.on ? 0.11 : 0.07)))
                )
                .overlay(Capsule().strokeBorder(Theme.stroke, lineWidth: prominent ? 0 : 1))
                .scaleEffect(configuration.isPressed ? 0.97 : 1)
                .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
                .onHover { hover.on = $0 }
                .contentShape(Capsule())
        }
    }
}

// MARK: - Permiso de Accesibilidad

private struct PermissionCard: View {
    @EnvironmentObject private var k: Keeper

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
                Button("Abrir Ajustes") { k.requestAccessibility(); k.openAccessibilitySettings() }
                    .font(.system(size: 11, weight: .semibold))
                    .buttonStyle(.link)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.orange.opacity(0.1)))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Color.orange.opacity(0.25)))
        .transition(.opacity.combined(with: .move(edge: .top)))
    }
}

// MARK: - Duración

private struct DurationPicker: View {
    @EnvironmentObject private var k: Keeper

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Durante cuánto tiempo")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.secondary)
            HStack(spacing: 6) {
                ForEach(KeepDuration.allCases) { d in
                    Chip(duration: d)
                }
            }
        }
    }
}

private struct Chip: View {
    @EnvironmentObject private var k: Keeper
    let duration: KeepDuration
    @StateObject private var hover = HoverState()

    private var selected: Bool { k.isActive && k.duration == duration }
    private var enabled: Bool { duration != .untilEndOfDay || k.endOfDayAvailable }

    var body: some View {
        Button { k.start(duration) } label: {
            label
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .padding(.horizontal, duration == .untilEndOfDay ? 10 : 0)
                .frame(maxWidth: duration == .untilEndOfDay ? nil : .infinity, minHeight: 30)
                .fixedSize(horizontal: duration == .untilEndOfDay, vertical: false)
                .foregroundStyle(selected ? Color.black.opacity(0.85) : Color.primary)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(selected ? AnyShapeStyle(Theme.mint)
                                       : AnyShapeStyle(Color.primary.opacity(hover.on ? 0.1 : 0.06)))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(selected ? Color.clear : Theme.stroke)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.4)
        .onHover { hover.on = $0 }
        .help(help)
        .contextMenu {
            if duration == .untilEndOfDay {
                Picker("Terminar a las", selection: $k.endHour) {
                    ForEach(14...23, id: \.self) { h in Text(String(format: "%02d:00", h)).tag(h) }
                }
            }
        }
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
                Text(String(format: "%02d:00", k.endHour)).fixedSize()
            }
        }
    }

    private var help: String {
        switch duration {
        case .forever: return "Sin límite"
        case .untilEndOfDay: return "Hasta el fin de tu jornada · clic derecho para cambiar la hora"
        default: return "Durante \(hoursText(duration))"
        }
    }

    private func hoursText(_ d: KeepDuration) -> String {
        switch d {
        case .oneHour: return "1 hora"
        case .twoHours: return "2 horas"
        case .fourHours: return "4 horas"
        default: return ""
        }
    }
}

// MARK: - Estadísticas

private struct StatsRow: View {
    @EnvironmentObject private var k: Keeper

    var body: some View {
        HStack(spacing: 8) {
            StatTile(title: "Toques hoy", value: "\(k.nudgesToday)") {
                Image(systemName: "cursorarrow.motionlines")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
            }
            StatTile(title: "En verde", value: Format.duration(k.activeSecondsToday, seconds: false)) {
                Circle()
                    .fill(k.isActive ? Theme.mint : Color.gray)
                    .frame(width: 7, height: 7)
                    .shadow(color: k.isActive ? Theme.mint : .clear, radius: 3)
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
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Theme.card))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Theme.stroke))
    }
}

// MARK: - Pie

private struct Footer: View {
    @EnvironmentObject private var k: Keeper

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Abrir al iniciar sesión").font(.system(size: 12))
                Spacer()
                Toggle("", isOn: Binding(get: { k.launchAtLogin }, set: { k.setLaunchAtLogin($0) }))
                    .labelsHidden()
                    .toggleStyle(.switch)
                    .controlSize(.mini)
                    .tint(Theme.green)
            }

            Divider().opacity(0.5)

            HStack {
                Text("Pulso 1.0")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.tertiary)
                Spacer()
                Button("Salir") { NSApp.terminate(nil) }
                    .buttonStyle(.plain)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
                    .keyboardShortcut("q")
            }
        }
    }
}

// MARK: - Formato

enum Format {
    static func duration(_ t: TimeInterval, seconds: Bool) -> String {
        let total = Int(t)
        let h = total / 3600, m = (total % 3600) / 60, s = total % 60
        if seconds && total < 60 { return "\(s) s" }
        if h > 0 { return m > 0 ? "\(h) h \(m) min" : "\(h) h" }
        return "\(m) min"
    }
}
