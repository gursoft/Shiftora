import XCTest
@testable import Shiftora

/// Swift port of tests/AlarmRulesTest.java (same 13 assertions).
final class AlarmRulesTests: XCTestCase {
    private func at(_ y: Int, _ m: Int, _ d: Int, _ h: Int, _ min: Int, _ zone: TimeZone) -> Date {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = zone
        return c.date(from: DateComponents(year: y, month: m, day: d, hour: h, minute: min))!
    }

    func testRules() {
        let tr = TimeZone(identifier: "Europe/Istanbul")!
        let d = Day(year: 2026, month: 10, day: 20)
        let now = at(2026, 10, 20, 0, 0, tr)
        let epoch = Date(timeIntervalSince1970: 0)

        XCTAssertNil(AlarmRules.trigger(day: d, minutes: 390, offset: 0, enabled: false, zone: tr, now: now))
        XCTAssertEqual(AlarmRules.trigger(day: d, minutes: 390, offset: 0, enabled: true, zone: tr, now: now), at(2026, 10, 20, 6, 30, tr))
        XCTAssertNil(AlarmRules.trigger(day: d, minutes: 390, offset: 0, enabled: true, zone: tr, now: now.addingTimeInterval(7 * 3600)))
        XCTAssertEqual(AlarmRules.trigger(day: Day(year: 2027, month: 1, day: 1), minutes: 1410, offset: -1, enabled: true, zone: tr, now: epoch), at(2026, 12, 31, 23, 30, tr))
        XCTAssertEqual(AlarmRules.trigger(day: d, minutes: 0, offset: -1, enabled: true, zone: tr, now: epoch), at(2026, 10, 19, 0, 0, tr))
        let berlin = TimeZone(identifier: "Europe/Berlin")!
        XCTAssertEqual(AlarmRules.trigger(day: Day(year: 2026, month: 3, day: 29), minutes: 150, offset: 0, enabled: true, zone: berlin, now: epoch), at(2026, 3, 29, 3, 30, berlin))
        XCTAssertEqual(AlarmRules.language("auto", phone: "tr"), "tr")
        XCTAssertEqual(AlarmRules.language("auto", phone: "de"), "en")
        XCTAssertEqual(AlarmRules.language("en", phone: "tr"), "en")
        XCTAssertEqual(AlarmRules.language("tr", phone: "en"), "tr")
        let occurrence = AlarmRules.occurrence(day: d, shiftId: "day", minutes: 360, offset: 0)
        XCTAssertEqual(occurrence, AlarmRules.occurrence(day: d, shiftId: "day", minutes: 360, offset: 0))
        XCTAssertNotEqual(occurrence, AlarmRules.occurrence(day: d, shiftId: "day", minutes: 420, offset: 0))
        XCTAssertNotEqual(occurrence, AlarmRules.occurrence(day: d.plusDays(1), shiftId: "day", minutes: 360, offset: 0))
    }

    func testFallBackUsesEarlierInstant() {
        // java.time: 2026-10-25 02:30 Europe/Berlin -> 2026-10-25T00:30:00Z
        let berlin = TimeZone(identifier: "Europe/Berlin")!
        XCTAssertEqual(AlarmRules.trigger(day: Day(year: 2026, month: 10, day: 25), minutes: 150, offset: 0, enabled: true, zone: berlin, now: Date(timeIntervalSince1970: 0)),
                       Date(timeIntervalSince1970: 1_792_888_200))
    }

    func testCalendarHelpers() {
        XCTAssertEqual(Day(year: 2026, month: 3, day: 1).plusDays(-1).key, "2026-02-28")
        XCTAssertEqual(YearMonth(year: 2026, month: 12).plusMonths(1), YearMonth(year: 2027, month: 1))
        XCTAssertEqual(YearMonth(year: 2026, month: 1).plusMonths(-1), YearMonth(year: 2025, month: 12))
        XCTAssertEqual(YearMonth(year: 2028, month: 2).lengthOfMonth, 29)
        XCTAssertEqual(YearMonth(year: 2026, month: 12).firstDayOfWeek, 2) // 1 Dec 2026 is a Tuesday
        XCTAssertEqual(Day("2026-12-06")?.key, "2026-12-06")
    }
}
