import SwiftUI
import AlarmKit

/// Main screen: brand header, page title, tab content and the purple bottom navigation
/// (port of the Android MainActivity).
struct MainView: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var alarms: Alarms
    @Environment(\.openURL) private var openURL

    @State private var tab = 1
    @State private var month = YearMonth.now
    @State private var assignDay: Day?
    @State private var editing: EditTarget?
    @State private var showMonthPicker = false
    @State private var showLanguage = false
    @State private var toast: String?

    struct EditTarget: Identifiable {
        let id = UUID()
        let shift: Shift?
    }

    private func t(_ tr: String, _ en: String) -> String { L.t(tr, en) }

    var body: some View {
        // Reading `store.language` makes every text re-render when the language changes.
        let _ = store.language
        let titles = [t("Özet", "Overview"), t("Takvim", "Calendar"), t("Vardiyalar", "Shifts"), t("Ayarlar", "Settings")]
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 0) {
                        Image("Logo").resizable().frame(width: 32, height: 32)
                        Text("  SHIFTORA").font(.system(size: 13, weight: .bold)).tracking(13 * 0.15).foregroundStyle(Theme.purple)
                        Spacer()
                    }
                    Gap(14)
                    UiText(titles[tab], 34, Theme.purple, true)
                    UiText(subtitle, 14, Theme.muted, false)
                    Gap(20)
                    switch tab {
                    case 0: overview
                    case 1: calendar
                    case 2: shifts
                    default: settings
                    }
                    Gap(20)
                }
                .padding(18)
            }
            navBar(titles)
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
        }
        .background(Theme.bg.ignoresSafeArea())
        .confirmationDialog(assignDay.map { L.date($0) } ?? "", isPresented: Binding(get: { assignDay != nil }, set: { if !$0 { assignDay = nil } }), titleVisibility: .visible) {
            if let d = assignDay {
                ForEach(store.shifts) { s in
                    Button(s.name + "  ·  " + (s.enabled ? L.time(s.alarm) : t("Alarm kapalı", "Alarm off"))) {
                        store.days[d.key] = s.id
                        saveChanged()
                    }
                }
                Button(t("Vardiyayı kaldır", "Clear shift"), role: .destructive) {
                    store.days.removeValue(forKey: d.key)
                    saveChanged()
                }
                Button(t("Vazgeç", "Cancel"), role: .cancel) {}
            }
        }
        .sheet(item: $editing) { target in
            ShiftEditor(existing: target.shift) { saveChanged() }
                .environmentObject(store)
        }
        .sheet(isPresented: $showMonthPicker) {
            MonthPicker(month: $month)
        }
        .confirmationDialog(t("Dil seçimi", "Choose language"), isPresented: $showLanguage, titleVisibility: .visible) {
            Button(t("Telefon dili (Otomatik)", "Phone language (Automatic)")) { store.language = "auto" }
            Button("Türkçe") { store.language = "tr" }
            Button("English") { store.language = "en" }
            Button(t("Vazgeç", "Cancel"), role: .cancel) {}
        }
        .overlay(alignment: .bottom) {
            if let toast {
                Text(toast)
                    .font(.system(size: 14))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16).padding(.vertical, 10)
                    .background(Capsule().fill(Color.black.opacity(0.8)))
                    .padding(.bottom, 100)
                    .transition(.opacity)
            }
        }
    }

    private var subtitle: String {
        switch tab {
        case 1: return t("Aylık vardiya ve izinlerinizi planlayın", "Plan your shifts and days off")
        case 2: return t("Vardiyanız, renginiz, alarmınız", "Your shift, your color, your alarm")
        case 0: return t("Bir sonraki vardiyanıza hazır olun", "Ready for your next shift")
        default: return t("Shiftora’yı kendinize göre ayarlayın", "Make Shiftora your own")
        }
    }

    private func navBar(_ titles: [String]) -> some View {
        let icons = ["◷", "▦", "☷", "⚙"]
        return HStack(spacing: 0) {
            ForEach(0..<4, id: \.self) { j in
                Button { tab = j } label: {
                    Text(icons[j] + "\n" + titles[j])
                        .font(.system(size: 13, weight: .bold))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(j == tab ? Theme.purple : Color(argb: 0xFFE7E0F1))
                        .frame(maxWidth: .infinity, minHeight: 60)
                        .background(RoundedRectangle(cornerRadius: 23).fill(j == tab ? Color(argb: 0xFFFCFAFF) : .clear))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(titles[j])
                .accessibilityAddTraits(j == tab ? .isSelected : [])
            }
        }
        .padding(6)
        .background(RoundedRectangle(cornerRadius: 28).fill(Theme.purple))
    }

    private func saveChanged() {
        store.save()
        Task { await alarms.changed() }
    }

    private func showToast(_ message: String) {
        withAnimation { toast = message }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { withAnimation { if toast == message { toast = nil } } }
    }

    // MARK: - Calendar

    @ViewBuilder private var calendar: some View {
        Card {
            HStack {
                VStack(alignment: .leading, spacing: 0) {
                    UiText(t("Seçili ay", "Selected month"), 13, Theme.muted, false)
                    UiText(L.format(month.atDay(1).start(), "MMMM yyyy"), 23, Theme.purple, true)
                        .contentShape(Rectangle())
                        .onTapGesture { showMonthPicker = true }
                }
                UiButton("‹", height: 52, size: 20) { month = month.plusMonths(-1) }
                    .frame(width: 48)
                    .accessibilityLabel(t("Önceki ay", "Previous month"))
                UiButton("›", height: 52, size: 20) { month = month.plusMonths(1) }
                    .frame(width: 48)
                    .accessibilityLabel(t("Sonraki ay", "Next month"))
            }
        }
        Gap(14)
        Card(padding: 5) {
            HStack(spacing: 0) {
                ForEach(weekdayNames, id: \.self) { name in
                    Text(name).font(.system(size: 12, weight: .bold)).foregroundStyle(Theme.ink)
                        .frame(maxWidth: .infinity, minHeight: 36)
                }
            }
            let offset = month.firstDayOfWeek - 1
            let rows = (offset + month.lengthOfMonth + 6) / 7
            ForEach(0..<rows, id: \.self) { r in
                HStack(spacing: 0) {
                    ForEach(0..<7, id: \.self) { col in
                        dayCell(r * 7 + col - offset + 1)
                            .padding(.horizontal, 1)
                            .padding(.vertical, 2)
                    }
                }
            }
        }
        Gap(14)
        UiText(t("Güne dokunarak vardiya ekleyin veya değiştirin.", "Tap a day to add or change its shift."), 12, Theme.muted, false)
        Gap(14)
        alarmCard
        Card {
            UiText(t("Bu ay", "This month"), 18, Theme.purple, true)
            ForEach(store.shifts) { s in
                let count = store.days.filter { $0.key.hasPrefix(month.key) && $0.value == s.id }.count
                if count > 0 {
                    Gap(8)
                    UiText("●  " + s.name + "     " + String(count) + " " + t("gün", "days"), 15, Color(argb: s.color), true)
                }
            }
        }
        Gap(14)
    }

    private var weekdayNames: [String] {
        let f = DateFormatter()
        f.locale = L.locale
        let s = f.shortWeekdaySymbols ?? ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
        return Array(s[1...]) + [s[0]]
    }

    @ViewBuilder private func dayCell(_ dayNumber: Int) -> some View {
        if dayNumber < 1 || dayNumber > month.lengthOfMonth {
            Color.clear.frame(maxWidth: .infinity).frame(height: 82)
        } else {
            let d = month.atDay(dayNumber)
            let s = store.on(d)
            let color = s?.color ?? Theme.mutedARGB
            let today = d == Day.today
            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    Text(String(dayNumber)).font(.system(size: 16, weight: .bold)).foregroundStyle(Color(argb: color))
                    Spacer(minLength: 0)
                    if let s, s.enabled {
                        Text("•").font(.system(size: 14, weight: .bold)).foregroundStyle(Color(argb: color))
                    }
                }
                Spacer(minLength: 0)
                if let s {
                    Text(s.name)
                        .font(.system(size: 10, weight: .bold))
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .foregroundStyle(Theme.contrast(color))
                        .padding(.vertical, 7)
                        .padding(.horizontal, 1)
                        .frame(maxWidth: .infinity)
                        .background(RoundedRectangle(cornerRadius: 8).fill(Color(argb: color)))
                }
            }
            .padding(3)
            .frame(maxWidth: .infinity)
            .frame(height: 82)
            .background(RoundedRectangle(cornerRadius: 12).fill(s == nil ? Color(argb: 0xFFF9F7FC) : Theme.blend(color)))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(today ? Color(argb: color) : Color(argb: 0xFFE9E3EE), lineWidth: 1))
            .contentShape(Rectangle())
            .onTapGesture { assignDay = d }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(L.date(d) + " · " + (s?.name ?? t("Vardiya yok", "No shift")))
            .accessibilityAddTraits(.isButton)
        }
    }

    // MARK: - Alarm card

    @ViewBuilder private var alarmCard: some View {
        let next = Alarms.next(store: store)
        let message: String = {
            if !alarms.authorized { return t("Alarm izni gerekli. Ayarlardan etkinleştirin.", "Alarm permission required. Enable it in Settings.") }
            guard let next else { return t("Planlanmış alarm yok", "No upcoming alarm") }
            if !alarms.isScheduled(next) { return t("Alarm kurulamadı. Ayarları kontrol edin.", "Alarm could not be scheduled. Check settings.") }
            return L.format(next.at, "d MMM · HH:mm") + "\n" + next.title
        }()
        Card {
            UiText(t("Sıradaki alarm", "Next alarm"), 15, Theme.purple, true)
            Gap(8)
            UiText(message, 19, Theme.ink, true)
        }
        .contentShape(Rectangle())
        .onTapGesture { tab = 3 }
        Gap(14)
    }

    // MARK: - Overview

    @ViewBuilder private var overview: some View {
        alarmCard
        let today = Day.today
        let s = store.on(today)
        Card {
            UiText(t("Bugün", "Today") + " · " + L.date(today), 18, Theme.purple, true)
            Gap(12)
            UiText(s?.name ?? t("Vardiya seçilmedi", "No shift selected"), 28, s.map { Color(argb: $0.color) } ?? Theme.ink, true)
            if let s { UiText(L.time(s.start) + " – " + L.time(s.end), 18, Theme.muted, false) }
            UiButton(t("Bugünü düzenle", "Edit today")) { assignDay = today }
        }
        Gap(14)
        Card {
            UiText(t("Gelecek 7 gün", "Next 7 days"), 18, Theme.purple, true)
            ForEach(1...7, id: \.self) { i in
                let d = today.plusDays(i)
                let sh = store.on(d)
                Gap(12)
                UiText(L.date(d) + "  ·  " + (sh?.name ?? "—"), 14, sh.map { Color(argb: $0.color) } ?? Theme.muted, true)
                    .contentShape(Rectangle())
                    .onTapGesture { assignDay = d }
            }
        }
        Gap(14)
    }

    // MARK: - Shifts

    @ViewBuilder private var shifts: some View {
        UiButton(t("＋ Yeni vardiya", "＋ New shift")) { editing = EditTarget(shift: nil) }
        Gap(12)
        ForEach(store.shifts) { s in
            Card {
                UiText("●  " + s.name, 22, Color(argb: s.color), true)
                Gap(8)
                UiText(L.time(s.start) + " – " + L.time(s.end), 16, Theme.ink, false)
                UiText(s.enabled ? t("Alarm: ", "Alarm: ") + L.time(s.alarm) + (s.offset < 0 ? t(" · Önceki gün", " · Previous day") : "") : t("Alarm kapalı", "Alarm off"), 14, Theme.muted, false)
                UiButton(t("Düzenle", "Edit")) { editing = EditTarget(shift: s) }
            }
            Gap(14)
        }
    }

    // MARK: - Settings

    @ViewBuilder private var settings: some View {
        let pref = store.language
        Card {
            UiText(t("Dil", "Language"), 19, Theme.purple, true)
            UiButton(pref == "auto" ? t("Telefon dili (Otomatik)", "Phone language (Automatic)") : pref == "tr" ? "Türkçe" : "English") { showLanguage = true }
        }
        Gap(14)
        Card {
            UiText(t("Alarm izinleri", "Alarm permissions"), 19, Theme.purple, true)
            UiButton((alarms.authorized ? "✓ " : "! ") + t("Alarmlar ve hatırlatıcılar", "Alarms & reminders")) {
                if alarms.authorized {
                    showToast(t("İzin hazır", "Permission ready"))
                } else if alarms.notDetermined {
                    Task { await alarms.requestAuthorization() }
                } else if let url = URL(string: UIApplication.openSettingsURLString) {
                    openURL(url)
                }
            }
            UiText(t("İlk kullanımda alarm iznini verin. İzin reddedildiyse iOS Ayarlar > Shiftora bölümünden açabilirsiniz. Alarm kilit ekranında Durdur ve 5 dk ertele düğmeleriyle görünür.",
                     "Allow alarms on first use. If you denied it, enable it in iOS Settings > Shiftora. The alarm appears on the lock screen with Dismiss and Snooze 5 min."), 13, Theme.muted, false)
        }
        Gap(14)
        Card {
            UiText(t("Ses ve deneme", "Sound & test"), 19, Theme.purple, true)
            UiButton(t("Telefon alarm sesi ve ses seviyesi", "Phone alarm sound & volume")) {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
            UiButton(t("10 saniye sonra test alarmı", "Test alarm in 10 seconds")) {
                guard alarms.authorized else {
                    if alarms.notDetermined { Task { await alarms.requestAuthorization() } }
                    showToast(t("Önce alarm iznini açın.", "Enable alarm permission first."))
                    return
                }
                Task { await alarms.scheduleTest() }
                showToast(t("Test alarmı 10 saniye sonra çalacak.", "Test alarm scheduled in 10 seconds."))
            }
        }
        Gap(14)
        Card {
            UiText(t("Nasıl kullanılır?", "How to use"), 19, Theme.purple, true)
            Gap(10)
            UiText(t("1. Vardiyalar bölümünde saatleri, renkleri ve alarmları düzenleyin.\n2. Takvimde güne dokunup vardiyayı seçin.\n3. FREE ve izin günlerinde Alarm kur seçeneğini kapatın.\n4. Sıradaki alarm kartından kurulumu kontrol edin.\n\nGece yarısı vardiyaları için Önceki gün seçeneğini kullanın. Vardiya düzenlemek çalan/ertelenmiş alarmı durdurur ve planı yeniler.\n\nAlarmlar iOS alarm altyapısıyla (AlarmKit) kurulur; uygulama kapalıyken, sessiz modda ve Odak açıkken de çalar. Telefon kapalıyken çalamaz. Saat dilimi değişirse planı yenilemek için uygulamayı açın.\n\nAlarmlar Shiftora tarafından çalınır; Saat uygulamasının listesine eklenmez.",
                     "1. Edit times, colors and alarms in Shifts.\n2. Tap a calendar date and assign a shift.\n3. Disable Set alarm for FREE days and leave.\n4. Check the Next alarm card.\n\nUse Previous day for midnight shifts. Editing the schedule stops a ringing/snoozed alarm and refreshes the plan.\n\nAlarms use the iOS alarm system (AlarmKit); they ring while the app is closed, in silent mode and during Focus. They cannot ring while the phone is powered off. After a time zone change, open the app to refresh the plan.\n\nAlarms ring through Shiftora; they are not added to the Clock app list."), 14, Theme.ink, false)
        }
        Gap(14)
        UiText("Shiftora 1.0.0 · " + t("Çevrimdışı vardiya planlayıcı", "Offline shift planner"), 12, Theme.muted, false)
    }
}

/// Month chooser opened by tapping the month title (Android DatePickerDialog).
struct MonthPicker: View {
    @Binding var month: YearMonth
    @Environment(\.dismiss) private var dismiss
    @State private var date = Date()

    var body: some View {
        NavigationStack {
            DatePicker("", selection: $date, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .tint(Theme.purple)
                .environment(\.locale, L.locale)
                .padding()
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button(L.t("Vazgeç", "Cancel")) { dismiss() } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button(L.t("Tamam", "OK")) {
                            let d = Day(date: date)
                            month = YearMonth(year: d.year, month: d.month)
                            dismiss()
                        }
                    }
                }
        }
        .presentationDetents([.medium, .large])
        .onAppear { date = month.atDay(1).start() }
    }
}
