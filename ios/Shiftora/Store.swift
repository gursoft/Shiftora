import Foundation
import Combine

struct Shift: Codable, Identifiable, Equatable {
    var id: String
    var name: String
    var start: Int
    var end: Int
    var color: Int
    var enabled: Bool
    var alarm: Int
    var offset: Int
}

/// Local storage for shift templates and calendar assignments (port of the Android Store class).
final class Store: ObservableObject {
    static let shared = Store()

    let prefs = UserDefaults.standard
    @Published var shifts: [Shift] = []
    @Published var days: [String: String] = [:]
    @Published var language: String {
        didSet { prefs.set(language, forKey: "language") }
    }

    private init() {
        language = prefs.string(forKey: "language") ?? "auto"
        if let data = prefs.data(forKey: "shifts"), let list = try? JSONDecoder().decode([Shift].self, from: data) {
            shifts = list
        }
        if let data = prefs.data(forKey: "days"), let map = try? JSONDecoder().decode([String: String].self, from: data) {
            days = map
        }
        if prefs.object(forKey: "shifts") == nil {
            shifts = [
                Shift(id: "day", name: "08–16", start: 480, end: 960, color: 0xFF349FEC, enabled: true, alarm: 390, offset: 0),
                Shift(id: "evening", name: "16–00", start: 960, end: 0, color: 0xFF9562CD, enabled: true, alarm: 870, offset: 0),
                Shift(id: "night", name: "00–08", start: 0, end: 480, color: 0xFF5270AD, enabled: true, alarm: 1350, offset: -1),
                Shift(id: "free", name: "FREE", start: 0, end: 0, color: 0xFF18A67C, enabled: false, alarm: 480, offset: 0),
                Shift(id: "leave", name: L.t("Yıllık izin", "Annual leave"), start: 0, end: 0, color: 0xFFFFB66B, enabled: false, alarm: 480, offset: 0),
            ]
            save()
        }
    }

    func get(_ id: String?) -> Shift? {
        guard let id else { return nil }
        return shifts.first { $0.id == id }
    }

    func on(_ day: Day) -> Shift? { get(days[day.key]) }

    func save() {
        prefs.set(try? JSONEncoder().encode(shifts), forKey: "shifts")
        prefs.set(try? JSONEncoder().encode(days), forKey: "days")
    }
}
