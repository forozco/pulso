import Foundation

/// Formato corto de duraciones para la interfaz: "45 s", "17 min", "2 h", "2 h 5 min".
public enum DurationText {
    public static func short(_ interval: TimeInterval, showSeconds: Bool = false) -> String {
        let total = max(0, Int(interval))
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        if showSeconds && total < 60 { return "\(total) s" }
        if hours > 0 { return minutes > 0 ? "\(hours) h \(minutes) min" : "\(hours) h" }
        return "\(minutes) min"
    }

    /// "18:00"
    public static func hour(_ hour: Int) -> String {
        String(format: "%02d:00", hour)
    }
}
