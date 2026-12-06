import Foundation

/// Language helper, same rules as the Android L class.
enum L {
    static var phoneLanguage: String {
        guard let first = Locale.preferredLanguages.first else { return "" }
        return Locale(identifier: first).language.languageCode?.identifier ?? ""
    }

    static var code: String {
        AlarmRules.language(UserDefaults.standard.string(forKey: "language") ?? "auto", phone: phoneLanguage)
    }

    static var locale: Locale { Locale(identifier: code == "tr" ? "tr_TR" : "en_US") }

    static func t(_ tr: String, _ en: String) -> String { code == "tr" ? tr : en }

    static func time(_ m: Int) -> String { String(format: "%02d:%02d", m / 60, m % 60) }

    static func format(_ date: Date, _ pattern: String) -> String {
        let f = DateFormatter()
        f.locale = locale
        f.timeZone = .current
        f.dateFormat = pattern
        return f.string(from: date)
    }

    static func date(_ d: Day) -> String { format(d.start(), "d MMMM yyyy") }
}
