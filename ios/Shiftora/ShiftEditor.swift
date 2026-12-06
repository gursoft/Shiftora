import SwiftUI

/// New / edit shift form (port of the Android editShift dialog).
struct ShiftEditor: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss

    let existing: Shift?
    let onSave: () -> Void

    @State private var shift: Shift
    @State private var nameError = false
    @State private var colorInfo = ""
    @State private var openTime: Int?
    @State private var confirmDelete = false
    @State private var previous: Bool

    private static let colors = [0xFF349FEC, 0xFF18A67C, 0xFFFFB66B, 0xFF9562CD, 0xFF5270AD, 0xFFE46D82, 0xFF7E8B96, 0xFFBA762F]

    init(existing: Shift?, onSave: @escaping () -> Void) {
        self.existing = existing
        self.onSave = onSave
        let s = existing ?? Shift(id: UUID().uuidString, name: "", start: 480, end: 960, color: 0xFF349FEC, enabled: true, alarm: 390, offset: 0)
        _shift = State(initialValue: s)
        _previous = State(initialValue: s.offset < 0)
    }

    private func t(_ tr: String, _ en: String) -> String { L.t(tr, en) }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    UiText(existing == nil ? t("Yeni vardiya", "New shift") : t("Vardiyayı düzenle", "Edit shift"), 20, Theme.ink, true)
                    Gap(16)
                    TextField(t("Vardiya adı", "Shift name"), text: $shift.name)
                        .font(.system(size: 17))
                        .foregroundStyle(Theme.ink)
                        .textInputAutocapitalization(.characters)
                        .submitLabel(.done)
                        .onChange(of: shift.name) { _, v in
                            if v.count > 32 { shift.name = String(v.prefix(32)) }
                            if !v.trimmingCharacters(in: .whitespaces).isEmpty { nameError = false }
                        }
                        .padding(.vertical, 10)
                        .overlay(alignment: .bottom) { Rectangle().fill(nameError ? Color(argb: 0xFFA44541) : Theme.purple).frame(height: 2) }
                    if nameError {
                        Gap(4)
                        UiText(t("Ad girin", "Enter a name"), 13, Color(argb: 0xFFA44541), false)
                    }
                    timeField(t("Başlama saati", "Start time"), index: 0, value: $shift.start)
                    timeField(t("Bitiş saati", "End time"), index: 1, value: $shift.end)
                    Gap(10)
                    UiText(t("Renk", "Color"), 15, Theme.purple, true)
                    HStack(spacing: 0) {
                        ForEach(Self.colors, id: \.self) { hex in
                            Button {
                                shift.color = hex
                                colorInfo = t("Seçili renk: ", "Selected color: ") + String(format: "#%06X", hex & 0xFFFFFF)
                            } label: {
                                Text("●").font(.system(size: 29, weight: .bold)).foregroundStyle(Color(argb: hex))
                                    .frame(maxWidth: .infinity, minHeight: 48)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(String(format: "#%06X", hex & 0xFFFFFF))
                        }
                    }
                    UiText(colorInfo, 13, Theme.muted, false)
                    CheckRow(title: t("Alarm kur", "Set alarm"), isOn: $shift.enabled)
                    if shift.enabled {
                        timeField(t("Alarm saati", "Alarm time"), index: 2, value: $shift.alarm)
                        CheckRow(title: t("Alarm önceki gün çalsın", "Ring on the previous day"), isOn: $previous)
                    }
                    UiText(t("Değişiklikler bu vardiyanın atandığı günlere uygulanır. FREE ve izin için alarmı kapatabilirsiniz.",
                             "Changes apply to every date using this shift. Turn off the alarm for FREE days and leave."), 12, Theme.muted, false)
                }
                .padding(20)
            }
            HStack(spacing: 20) {
                if existing != nil {
                    Button(t("Sil", "Delete")) { confirmDelete = true }
                }
                Spacer()
                Button(t("Vazgeç", "Cancel")) { dismiss() }
                Button(t("Kaydet", "Save")) { save() }
            }
            .font(.system(size: 15, weight: .bold))
            .foregroundStyle(Theme.purple)
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
        }
        .background(Color(argb: 0xFFFEFDFF).ignoresSafeArea())
        .alert(t("Vardiya silinsin mi?", "Delete shift?"), isPresented: $confirmDelete) {
            Button(t("Sil", "Delete"), role: .destructive) {
                store.shifts.removeAll { $0.id == shift.id }
                store.days = store.days.filter { $0.value != shift.id }
                onSave()
                dismiss()
            }
            Button(t("Vazgeç", "Cancel"), role: .cancel) {}
        } message: {
            Text(t("Bu vardiya takvimdeki tüm günlerden de kaldırılır.", "This shift will also be removed from all calendar dates."))
        }
        .presentationDetents([.large])
    }

    private func save() {
        let value = shift.name.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.isEmpty { nameError = true; return }
        shift.name = value
        shift.offset = previous ? -1 : 0
        if let i = store.shifts.firstIndex(where: { $0.id == shift.id }) {
            store.shifts[i] = shift
        } else {
            store.shifts.append(shift)
        }
        onSave()
        dismiss()
    }

    @ViewBuilder
    private func timeField(_ label: String, index: Int, value: Binding<Int>) -> some View {
        UiButton(label + "  " + L.time(value.wrappedValue)) {
            withAnimation { openTime = openTime == index ? nil : index }
        }
        if openTime == index {
            DatePicker("", selection: Binding<Date>(
                get: { Day.today.start().addingTimeInterval(TimeInterval(value.wrappedValue * 60)) },
                set: { d in
                    let c = Day.calendar.dateComponents([.hour, .minute], from: d)
                    value.wrappedValue = (c.hour ?? 0) * 60 + (c.minute ?? 0)
                }), displayedComponents: .hourAndMinute)
                .datePickerStyle(.wheel)
                .labelsHidden()
                .environment(\.locale, Locale(identifier: "tr_TR")) // 24-hour wheel, same as the Android picker
                .frame(maxWidth: .infinity)
        }
    }
}
