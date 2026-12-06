# Shiftora 1.0.0
Offline Android shift planner with monthly calendar, editable shift colors/times,
optional alarms, previous-day alarms and automatic Turkish/English language selection.
Install `APK/Shiftora-v1.0.0.apk`, grant alarm/notification/full-screen permissions in
Settings and try the 10-second test. Assign shifts by tapping dates on the calendar.
Alarms use Android AlarmManager and Shiftora playback; they do not appear as entries
in the stock Clock app. Snooze is 5 minutes, automatic stop is 10 minutes.

Open this folder in Android Studio with JDK 17, Android SDK 35, AGP 8.9.1 and Gradle
8.11.1. The bundled development keystore matches the supplied test APK.
No runtime library dependencies or internet permission. Schedule data is stored in
local device-protected preferences to support alarms before first unlock after reboot.
No cloud backup; uninstalling removes data. Powered-off/force-stopped apps cannot ring.

Verification: 13 pure Java checks passed. All sources compiled against Android 35;
aapt2, javac, D8, zipalign and apksigner produced/verified the APK. Gradle dependency
resolution was unavailable in the build environment. No physical-device or emulator
test was performed. Verify lock-screen, reboot and battery-management behavior on
your device before relying on alarms. See README_TR.md for the full device checklist.
