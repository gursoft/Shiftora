# Shiftora Implementation Plan
Goal: Deliver an Android Studio project for the approved Shiftora design.
Architecture: Local JSON preferences, pure scheduling rules, Android scheduling adapter,
foreground alarm playback and native calendar/forms. All work executed inline per user request.
Spec: DESIGN.md
1. Test date/time eligibility: free days, past occurrences, previous-day midnight,
month/year rollover and DST. Implement AlarmRules and local storage.
2. Implement scheduler/receiver/service/activity. Check exact-alarm permission; reschedule
on reboot/timezone/edits; avoid replay; support dismiss/snooze and bounded playback.
3. Implement calendar and shift forms, language selection, permission controls and vector logo.
4. Run pure Java tests; assemble debug APK when SDK/dependencies available; inspect source,
manifest/resources and ZIP; document device-only checks and package.
Review focus: revoked permissions; prior-day alarm; FREE replacing a work shift; reboot before
unlock; full-screen permission denied. Native device checks must not be represented as run.
