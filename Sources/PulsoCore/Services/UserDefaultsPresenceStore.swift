import Foundation

public final class UserDefaultsPresenceStore: PresenceStore {
    private enum Key {
        static let stats = "pulso.stats.v1"
        static let endHour = "pulso.settings.endHour"
    }

    private let defaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    public func loadStats() -> DailyStats? {
        guard let data = defaults.data(forKey: Key.stats) else { return nil }
        return try? decoder.decode(DailyStats.self, from: data)
    }

    public func saveStats(_ stats: DailyStats) {
        guard let data = try? encoder.encode(stats) else { return }
        defaults.set(data, forKey: Key.stats)
    }

    public var endHour: Int? {
        get { defaults.object(forKey: Key.endHour) as? Int }
        set { defaults.set(newValue, forKey: Key.endHour) }
    }
}
