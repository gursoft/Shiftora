import Foundation

/// A calendar date without time, serialized as yyyy-MM-dd (same as java.time.LocalDate.toString()).
struct Day: Hashable, Comparable {
    let year: Int, month: Int, day: Int

    init(year: Int, month: Int, day: Int) { self.year = year; self.month = month; self.day = day }

    init?(_ key: String) {
        let p = key.split(separator: "-").compactMap { Int($0) }
        guard p.count == 3 else { return nil }
        self.init(year: p[0], month: p[1], day: p[2])
    }

    init(date: Date, calendar: Calendar = Day.calendar) {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        self.init(year: c.year!, month: c.month!, day: c.day!)
    }

    static var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = .current
        return c
    }

    static var today: Day { Day(date: Date()) }

    var key: String { String(format: "%04d-%02d-%02d", year, month, day) }

    /// Midnight of this date in the given calendar's time zone.
    func start(in calendar: Calendar = Day.calendar) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 0, minute: 0))!
    }

    func plusDays(_ n: Int) -> Day {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        let base = c.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
        return Day(date: c.date(byAdding: .day, value: n, to: base)!, calendar: c)
    }

    static func < (a: Day, b: Day) -> Bool { a.key < b.key }
}

/// A calendar month (java.time.YearMonth equivalent).
struct YearMonth: Hashable {
    let year: Int, month: Int

    static var now: YearMonth { let d = Day.today; return YearMonth(year: d.year, month: d.month) }

    func plusMonths(_ n: Int) -> YearMonth {
        let total = year * 12 + (month - 1) + n
        return YearMonth(year: total / 12, month: total % 12 + 1)
    }

    var lengthOfMonth: Int {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        let d = c.date(from: DateComponents(year: year, month: month, day: 1))!
        return c.range(of: .day, in: .month, for: d)!.count
    }

    /// ISO day of week of the 1st of the month: Monday = 1 ... Sunday = 7.
    var firstDayOfWeek: Int {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        let d = c.date(from: DateComponents(year: year, month: month, day: 1))!
        let w = c.component(.weekday, from: d) // Sunday = 1
        return w == 1 ? 7 : w - 1
    }

    func atDay(_ d: Int) -> Day { Day(year: year, month: month, day: d) }

    /// yyyy-MM, the prefix of every Day key in this month.
    var key: String { String(format: "%04d-%02d", year, month) }
}

/// Pure alarm rules, a direct port of the Android AlarmRules class.
enum AlarmRules {
    /// Alarm instant for a shift on `day`, or nil when disabled or not in the future.
    static func trigger(day: Day, minutes: Int, offset: Int, enabled: Bool, zone: TimeZone, now: Date) -> Date? {
        guard enabled else { return nil }
        guard (0...1439).contains(minutes), (-1...0).contains(offset) else { return nil }
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = zone
        let target = day.plusDays(offset)
        let midnight = target.start(in: cal)
        // Same as java.time: a wall time inside a DST gap moves forward by the gap length.
        guard let at = cal.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: midnight,
                                matchingPolicy: .nextTimePreservingSmallerComponents,
                                repeatedTimePolicy: .first, direction: .forward) else { return nil }
        return at > now ? at : nil
    }

    static func occurrence(day: Day, shiftId: String, minutes: Int, offset: Int) -> String {
        "\(day.key)/\(shiftId)/\(minutes)/\(offset)"
    }

    static func language(_ setting: String, phone: String) -> String {
        setting == "tr" || (setting == "auto" && phone == "tr") ? "tr" : "en"
    }
}
