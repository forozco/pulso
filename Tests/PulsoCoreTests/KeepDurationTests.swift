import XCTest
@testable import PulsoCore

final class KeepDurationTests: XCTestCase {
    private let start = Date.at(2026, 11, 24, 10)

    func testForeverHasNoEnd() {
        XCTAssertNil(KeepDuration.forever.endDate(from: start, endHour: 18))
    }

    func testFixedDurations() {
        XCTAssertEqual(KeepDuration.oneHour.endDate(from: start, endHour: 18), .at(2026, 11, 24, 11))
        XCTAssertEqual(KeepDuration.twoHours.endDate(from: start, endHour: 18), .at(2026, 11, 24, 12))
        XCTAssertEqual(KeepDuration.fourHours.endDate(from: start, endHour: 18), .at(2026, 11, 24, 14))
    }

    func testUntilEndOfDayUsesConfiguredHour() {
        XCTAssertEqual(KeepDuration.untilEndOfDay.endDate(from: start, endHour: 18), .at(2026, 11, 24, 18))
        XCTAssertEqual(KeepDuration.untilEndOfDay.endDate(from: start, endHour: 20), .at(2026, 11, 24, 20))
    }

    func testUntilEndOfDayUnavailableAfterHour() {
        XCTAssertTrue(KeepDuration.untilEndOfDay.isAvailable(at: .at(2026, 11, 24, 17, 59), endHour: 18))
        XCTAssertFalse(KeepDuration.untilEndOfDay.isAvailable(at: .at(2026, 11, 24, 18, 0), endHour: 18))
        XCTAssertTrue(KeepDuration.oneHour.isAvailable(at: .at(2026, 11, 24, 23), endHour: 18))
    }
}
