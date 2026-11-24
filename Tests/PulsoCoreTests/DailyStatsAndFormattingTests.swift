import XCTest
@testable import PulsoCore

final class DailyStatsTests: XCTestCase {
    func testDayKeyFormat() {
        XCTAssertEqual(DailyStats.dayKey(for: .at(2026, 3, 7, 9)), "2026-03-07")
    }

    func testKeepsStatsOnSameDay() {
        let stats = DailyStats(day: "2026-11-24", nudges: 5, activeSeconds: 600)
        XCTAssertEqual(stats.current(at: .at(2026, 11, 24, 23, 59)), stats)
    }

    func testResetsOnNewDay() {
        let stats = DailyStats(day: "2026-11-24", nudges: 5, activeSeconds: 600)
        XCTAssertEqual(stats.current(at: .at(2026, 11, 25, 0, 1)), DailyStats(day: "2026-11-25"))
    }
}

final class DurationTextTests: XCTestCase {
    func testShort() {
        XCTAssertEqual(DurationText.short(0), "0 min")
        XCTAssertEqual(DurationText.short(45, showSeconds: true), "45 s")
        XCTAssertEqual(DurationText.short(17 * 60), "17 min")
        XCTAssertEqual(DurationText.short(2 * 3600), "2 h")
        XCTAssertEqual(DurationText.short(2 * 3600 + 5 * 60), "2 h 5 min")
    }

    func testHour() {
        XCTAssertEqual(DurationText.hour(9), "09:00")
        XCTAssertEqual(DurationText.hour(18), "18:00")
    }
}
