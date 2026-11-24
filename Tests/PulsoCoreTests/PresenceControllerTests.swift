import XCTest
@testable import PulsoCore

@MainActor
final class PresenceControllerTests: XCTestCase {
    private var clock: TestClock!
    private var idle: FakeIdleTime!
    private var activity: FakeActivity!
    private var display: FakeDisplaySleep!
    private var accessibility: FakeAccessibility!
    private var store: InMemoryStore!
    private var sut: PresenceController!

    override func setUp() async throws {
        clock = TestClock(.at(2026, 11, 24, 10))
        idle = FakeIdleTime()
        activity = FakeActivity()
        display = FakeDisplaySleep()
        accessibility = FakeAccessibility()
        store = InMemoryStore()
        sut = makeController()
    }

    private func makeController() -> PresenceController {
        let clock = self.clock!
        return PresenceController(
            configuration: PresenceConfiguration(idleThreshold: 60, minimumNudgeInterval: 50),
            dependencies: PresenceDependencies(
                idleTime: idle, activity: activity, displaySleep: display,
                accessibility: accessibility, launchAtLogin: FakeLaunchAtLogin(),
                store: store, clock: { clock.now }
            )
        )
    }

    func testStartsPausedUntilLaunched() {
        XCTAssertFalse(sut.isActive)
        XCTAssertFalse(display.isPreventing)
    }

    func testStartPreventsDisplaySleep() {
        sut.start(.forever)
        XCTAssertTrue(sut.isActive)
        XCTAssertTrue(display.isPreventing)
        sut.pause()
        XCTAssertFalse(sut.isActive)
        XCTAssertFalse(display.isPreventing)
    }

    func testNudgesOnlyWhenIdleLongEnough() {
        sut.start(.forever)
        idle.seconds = 30
        clock.advance(1); sut.tick()
        XCTAssertEqual(activity.count, 0)

        idle.seconds = 61
        clock.advance(1); sut.tick()
        XCTAssertEqual(activity.count, 1)
        XCTAssertEqual(sut.stats.nudges, 1)
    }

    func testRespectsMinimumIntervalBetweenNudges() {
        sut.start(.forever)
        idle.seconds = 120
        clock.advance(1); sut.tick()
        clock.advance(10); sut.tick()
        XCTAssertEqual(activity.count, 1)
        clock.advance(50); sut.tick()
        XCTAssertEqual(activity.count, 2)
    }

    func testNeverNudgesWithoutAccessibility() {
        accessibility.isGranted = false
        sut.start(.forever)
        idle.seconds = 600
        clock.advance(1); sut.tick()
        XCTAssertEqual(activity.count, 0)
    }

    func testNeverNudgesWhilePaused() {
        idle.seconds = 600
        clock.advance(1); sut.tick()
        XCTAssertEqual(activity.count, 0)
    }

    func testTimedSessionPausesWhenItEnds() {
        sut.start(.oneHour)
        XCTAssertEqual(sut.remaining, 3600)
        clock.advance(3600); sut.tick()
        XCTAssertFalse(sut.isActive)
        XCTAssertNil(sut.remaining)
    }

    func testCountsActiveTimeButCapsLongGaps() {
        sut.start(.forever)
        clock.advance(1); sut.tick()
        clock.advance(1); sut.tick()
        XCTAssertEqual(sut.stats.activeSeconds, 2, accuracy: 0.001)
        clock.advance(3600); sut.tick() // p. ej. la Mac estuvo dormida
        XCTAssertEqual(sut.stats.activeSeconds, 7, accuracy: 0.001)
    }

    func testStatsResetAtMidnight() {
        clock.now = .at(2026, 11, 24, 23, 59)
        sut = makeController()
        sut.start(.forever)
        idle.seconds = 120
        clock.advance(1); sut.tick()
        XCTAssertEqual(sut.stats.nudges, 1)
        idle.seconds = 0
        clock.now = .at(2026, 11, 25, 0, 1); sut.tick()
        XCTAssertEqual(sut.stats.day, "2026-11-25")
        XCTAssertEqual(sut.stats.nudges, 0)
    }

    func testEndHourIsPersisted() {
        sut.endHour = 20
        XCTAssertEqual(store.endHour, 20)
        XCTAssertEqual(makeController().endHour, 20)
    }

    func testToggleFallsBackToForeverWhenEndOfDayPassed() {
        clock.now = .at(2026, 11, 24, 17)
        sut = makeController()
        sut.start(.untilEndOfDay)
        sut.pause()
        clock.now = .at(2026, 11, 24, 19); sut.tick()
        sut.toggle()
        XCTAssertEqual(sut.duration, .forever)
        XCTAssertTrue(sut.isActive)
    }
}
