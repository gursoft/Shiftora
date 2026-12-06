import Foundation
import SwiftUI
import AlarmKit

struct NextAlarm {
    var at: Date
    var key: String
    var title: String
    var token: String
}

/// A Shiftora alarm handed to AlarmKit, remembered so fired occurrences are never replayed.
struct ScheduledEntry: Codable {
    var id: String
    var at: Double
    var key: String
    var title: String
    var token: String
}

/// Scheduling adapter, the iOS counterpart of the Android Alarms/AlarmReceiver/AlarmService classes.
///
/// Android wakes the app when an alarm fires and then plans the next one. iOS never runs app code at
/// alarm time, so the upcoming occurrences are handed to AlarmKit in advance. AlarmKit rings like the
/// Clock app (silent mode and Focus included) and shows Dismiss / Snooze 5 min on the lock screen.
@MainActor
final class Alarms: ObservableObject {
    static let shared = Alarms()
    static let horizon = 40

    typealias Configuration = AlarmManager.AlarmConfiguration<ShiftAlarmMetadata>

    @Published private(set) var authorized = false
    @Published private(set) var notDetermined = true
    @Published private(set) var scheduledTimes: Set<Double> = []
    @Published private(set) var scheduleError: String?
    @Published var ringing: Alarm?

    private let manager = AlarmManager.shared
    private let prefs = UserDefaults.standard
    private var observer: Task<Void, Never>?
    private var running = false
    private var pending = false
    private var pendingCancelActive = false

    private init() {
        refreshAuthorization()
        scheduledTimes = Set(loadScheduled().map(\.at))
    }

    func start() {
        guard observer == nil else { return }
        update((try? manager.alarms) ?? [])
        observer = Task { [weak self] in
            guard let self else { return }
            for await alarms in self.manager.alarmUpdates {
                self.update(alarms)
            }
        }
    }

    private func update(_ alarms: [Alarm]) {
        ringing = alarms.first { alarm in
            if case .alerting = alarm.state { return true }
            return false
        }
    }

    func refreshAuthorization() {
        switch manager.authorizationState {
        case .authorized: authorized = true; notDetermined = false
        case .notDetermined: authorized = false; notDetermined = true
        default: authorized = false; notDetermined = false
        }
    }

    @discardableResult
    func requestAuthorization() async -> Bool {
        _ = try? await manager.requestAuthorization()
        refreshAuthorization()
        await schedule()
        return authorized
    }

    // MARK: - Rules

    static func upcoming(store: Store, now: Date = Date(), limit: Int) -> [NextAlarm] {
        let prefs = UserDefaults.standard
        var list: [NextAlarm] = []
        for (key, id) in store.days {
            guard let shift = store.get(id), let day = Day(key) else { continue }
            guard let at = AlarmRules.trigger(day: day, minutes: shift.alarm, offset: shift.offset,
                                              enabled: shift.enabled, zone: .current, now: now) else { continue }
            let token = AlarmRules.occurrence(day: day, shiftId: shift.id, minutes: shift.alarm, offset: shift.offset)
            if prefs.string(forKey: "firedToken_" + key) == token { continue }
            list.append(NextAlarm(at: at, key: key, title: shift.name + " · " + L.time(shift.start), token: token))
        }
        let snooze = prefs.double(forKey: "snoozeAt")
        if snooze > now.timeIntervalSince1970 * 1000 {
            list.append(NextAlarm(at: Date(timeIntervalSince1970: snooze / 1000), key: "snooze",
                                  title: prefs.string(forKey: "snoozeTitle") ?? "Shiftora", token: ""))
        }
        return Array(list.sorted { $0.at < $1.at }.prefix(limit))
    }

    static func next(store: Store) -> NextAlarm? { upcoming(store: store, limit: 1).first }

    func isScheduled(_ n: NextAlarm) -> Bool { scheduledTimes.contains(Self.millis(n.at)) }

    func title(for alarm: Alarm) -> String {
        loadScheduled().first { $0.id == alarm.id.uuidString }?.title ?? "Shiftora"
    }

    // MARK: - Scheduling

    /// Re-plans every upcoming alarm. A ringing or snoozed alarm is kept unless `cancelActive` is set.
    func schedule(cancelActive: Bool = false) async {
        pendingCancelActive = pendingCancelActive || cancelActive
        if running { pending = true; return }
        running = true
        repeat {
            pending = false
            let cancel = pendingCancelActive
            pendingCancelActive = false
            await perform(cancelActive: cancel)
        } while pending
        running = false
    }

    /// Schedule or calendar edits stop a ringing/snoozed alarm and rebuild the plan (Android Alarms.changed).
    func changed() async {
        prefs.removeObject(forKey: "snoozeAt")
        await schedule(cancelActive: true)
    }

    func scheduleTest() async {
        prefs.set(Date().timeIntervalSince1970 * 1000 + 10_000, forKey: "snoozeAt")
        prefs.set(L.t("Shiftora test alarmı", "Shiftora test alarm"), forKey: "snoozeTitle")
        await schedule()
    }

    func stop(_ alarm: Alarm) {
        try? manager.stop(id: alarm.id)
        ringing = nil
    }

    func snooze(_ alarm: Alarm) {
        do { try manager.countdown(id: alarm.id) } catch { try? manager.stop(id: alarm.id) }
        ringing = nil
    }

    private func perform(cancelActive: Bool) async {
        let store = Store.shared
        let nowMillis = Self.millis(Date())

        // Remember occurrences that already rang so a clock or time-zone change never replays them.
        for entry in loadScheduled() where entry.at <= nowMillis && entry.key != "snooze" {
            prefs.set(entry.token, forKey: "firedToken_" + entry.key)
        }
        if prefs.double(forKey: "snoozeAt") <= nowMillis { prefs.removeObject(forKey: "snoozeAt") }

        for alarm in (try? manager.alarms) ?? [] {
            if !cancelActive && Self.isActive(alarm) { continue }
            if Self.isActive(alarm) { try? manager.stop(id: alarm.id) }
            try? manager.cancel(id: alarm.id)
        }
        if cancelActive { ringing = nil }
        saveScheduled([])
        scheduledTimes = []
        scheduleError = nil

        refreshAuthorization()
        guard authorized else { return }

        var saved: [ScheduledEntry] = []
        for n in Self.upcoming(store: store, limit: Self.horizon) {
            let id = UUID()
            do {
                _ = try await manager.schedule(id: id, configuration: configuration(for: n))
                saved.append(ScheduledEntry(id: id.uuidString, at: Self.millis(n.at), key: n.key, title: n.title, token: n.token))
            } catch {
                scheduleError = String(describing: type(of: error))
                break
            }
        }
        saveScheduled(saved)
        scheduledTimes = Set(saved.map(\.at))
    }

    private func configuration(for n: NextAlarm) -> Configuration {
        let stop = AlarmButton(text: LocalizedStringResource(stringLiteral: L.t("Durdur", "Dismiss")),
                               textColor: .white, systemImageName: "stop.circle")
        let snooze = AlarmButton(text: LocalizedStringResource(stringLiteral: L.t("5 dk ertele", "Snooze 5 min")),
                                 textColor: .white, systemImageName: "zzz")
        let alert = AlarmPresentation.Alert(title: LocalizedStringResource(stringLiteral: n.title),
                                            stopButton: stop,
                                            secondaryButton: snooze,
                                            secondaryButtonBehavior: .countdown)
        let countdown = AlarmPresentation.Countdown(title: LocalizedStringResource(stringLiteral: L.t("Ertelendi · ", "Snoozed · ") + n.title))
        let attributes = AlarmAttributes(presentation: AlarmPresentation(alert: alert, countdown: countdown),
                                         metadata: ShiftAlarmMetadata(title: n.title),
                                         tintColor: Theme.purple)
        return Configuration(countdownDuration: Alarm.CountdownDuration(preAlert: nil, postAlert: 300),
                             schedule: .fixed(n.at),
                             attributes: attributes)
    }

    private static func isActive(_ alarm: Alarm) -> Bool {
        switch alarm.state {
        case .alerting, .countdown, .paused: return true
        default: return false
        }
    }

    static func millis(_ d: Date) -> Double { (d.timeIntervalSince1970 * 1000).rounded() }

    private func loadScheduled() -> [ScheduledEntry] {
        guard let data = prefs.data(forKey: "scheduled") else { return [] }
        return (try? JSONDecoder().decode([ScheduledEntry].self, from: data)) ?? []
    }

    private func saveScheduled(_ list: [ScheduledEntry]) {
        prefs.set(try? JSONEncoder().encode(list), forKey: "scheduled")
    }
}
