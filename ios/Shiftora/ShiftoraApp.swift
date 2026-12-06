import SwiftUI
import AlarmKit

@main
struct ShiftoraApp: App {
    @StateObject private var store = Store.shared
    @StateObject private var alarms = Alarms.shared
    @Environment(\.scenePhase) private var phase

    var body: some Scene {
        WindowGroup {
            MainView()
                .environmentObject(store)
                .environmentObject(alarms)
                .environment(\.locale, L.locale)
                .tint(Theme.purple)
                .preferredColorScheme(.light)
                .fullScreenCover(item: $alarms.ringing) { alarm in
                    AlarmRingView(alarm: alarm)
                        .environmentObject(alarms)
                        .environmentObject(store)
                }
                .task {
                    alarms.start()
                    await alarms.schedule()
                }
                .onChange(of: phase) { _, now in
                    if now == .active {
                        alarms.refreshAuthorization()
                        Task { await alarms.schedule() }
                    }
                }
                .onReceive(NotificationCenter.default.publisher(for: .NSSystemTimeZoneDidChange)) { _ in
                    Task { await alarms.schedule() }
                }
                .onReceive(NotificationCenter.default.publisher(for: .NSSystemClockDidChange)) { _ in
                    Task { await alarms.schedule() }
                }
        }
    }
}

/// In-app ringing screen shown while an alarm alerts and Shiftora is open (port of AlarmActivity).
struct AlarmRingView: View {
    @EnvironmentObject var alarms: Alarms
    @EnvironmentObject var store: Store
    let alarm: Alarm

    var body: some View {
        let _ = store.language
        VStack(spacing: 0) {
            Spacer()
            Image("Logo").resizable().frame(width: 84, height: 84)
            Gap(32)
            Text("Shiftora").font(.system(size: 28, weight: .bold)).foregroundStyle(Theme.purple)
            Gap(16)
            TimelineView(.everyMinute) { context in
                Text(L.format(context.date, "HH:mm")).font(.system(size: 64)).foregroundStyle(Theme.ink)
            }
            Text(alarms.title(for: alarm))
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(Theme.purple)
                .multilineTextAlignment(.center)
            Gap(40)
            UiButton(L.t("Alarmı durdur", "Dismiss alarm"), height: 64) { alarms.stop(alarm) }
            UiButton(L.t("5 dakika ertele", "Snooze 5 minutes"), height: 64) { alarms.snooze(alarm) }
            Spacer()
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.bg.ignoresSafeArea())
    }
}
