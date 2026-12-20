import Foundation

/// Qué mantiene despierto Pulso mientras está activo.
public enum KeepMode: String, CaseIterable, Identifiable, Codable, Sendable {
    /// El modo de siempre: simula actividad (cursor 1 px) y deja la pantalla encendida.
    /// Mantiene Teams, Slack, etc. en verde. Requiere Accesibilidad.
    case presence
    /// Solo evita que la Mac se duerma. Las pantallas se pueden apagar, pero agentes de IA,
    /// SSH, descargas y escritorio remoto siguen trabajando. No mueve el cursor.
    case keepAwake
    /// Evita que la pantalla se apague (y con ello la Mac), sin mover el cursor.
    /// Para agentes que necesitan ver o usar la interfaz gráfica.
    case keepDisplayAwake

    public var id: Self { self }

    /// Si en este modo se simula actividad del usuario.
    public var simulatesActivity: Bool { self == .presence }

    /// Si este modo necesita el permiso de Accesibilidad.
    public var needsAccessibility: Bool { simulatesActivity }

    /// Qué aserción de energía pide este modo.
    public var sleepPrevention: SleepPrevention {
        switch self {
        case .presence, .keepDisplayAwake: return .display
        case .keepAwake: return .system
        }
    }
}

/// Nivel de aserción de energía de macOS.
public enum SleepPrevention: Sendable, Equatable {
    /// `PreventUserIdleDisplaySleep`: ni la pantalla ni la Mac se duermen por inactividad.
    case display
    /// `PreventUserIdleSystemSleep`: la Mac no se duerme, pero la pantalla sí puede apagarse.
    case system
}
