import SwiftUI

/// Colors and building blocks matching the Android Ui class.
enum Theme {
    static let purple = Color(argb: 0xFF6B568D)
    static let bg = Color(argb: 0xFFF6F4F9)
    static let ink = Color(argb: 0xFF39333F)
    static let muted = Color(argb: 0xFF8C8597)
    static let mutedARGB = 0xFF8C8597

    /// Light tint used for calendar cells (Android MainActivity.blend).
    static func blend(_ c: Int) -> Color {
        let r = (c >> 16) & 0xFF, g = (c >> 8) & 0xFF, b = c & 0xFF
        return Color(red: Double((r + 9 * 250) / 10) / 255, green: Double((g + 9 * 248) / 10) / 255, blue: Double((b + 9 * 253) / 10) / 255)
    }

    /// Readable text color on top of a shift color (Android MainActivity.contrast).
    static func contrast(_ c: Int) -> Color {
        let r = Double((c >> 16) & 0xFF), g = Double((c >> 8) & 0xFF), b = Double(c & 0xFF)
        return 0.2126 * r + 0.7152 * g + 0.0722 * b > 165 ? Color(argb: 0xFF342C3C) : .white
    }
}

extension Color {
    init(argb: Int) {
        self.init(.sRGB,
                  red: Double((argb >> 16) & 0xFF) / 255,
                  green: Double((argb >> 8) & 0xFF) / 255,
                  blue: Double(argb & 0xFF) / 255,
                  opacity: Double((argb >> 24) & 0xFF) / 255)
    }
}

/// Text with the size/color/weight signature of Android Ui.text.
struct UiText: View {
    let text: String
    let size: CGFloat
    let color: Color
    let bold: Bool

    init(_ text: String, _ size: CGFloat, _ color: Color, _ bold: Bool) {
        self.text = text; self.size = size; self.color = color; self.bold = bold
    }

    var body: some View {
        Text(text)
            .font(.system(size: size, weight: bold ? .bold : .regular))
            .foregroundStyle(color)
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// White rounded card with a thin border (Android Ui.card).
struct Card<Content: View>: View {
    var padding: CGFloat = 16
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) { content }
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 24).fill(Color(argb: 0xFFFEFDFF)))
            .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color(argb: 0xFFE2DDE8), lineWidth: 1))
    }
}

/// Material style button with purple label (Android Ui.button).
struct UiButton: View {
    let title: String
    var height: CGFloat? = nil
    var size: CGFloat = 14
    let action: () -> Void

    init(_ title: String, height: CGFloat? = nil, size: CGFloat = 14, action: @escaping () -> Void) {
        self.title = title; self.height = height; self.size = size; self.action = action
    }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: size, weight: .medium))
                .foregroundStyle(Theme.purple)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)
                .frame(maxWidth: .infinity, minHeight: max(36, (height ?? 48) - 12))
                .background(RoundedRectangle(cornerRadius: 2).fill(Color(argb: 0xFFD6D7D7)))
                .shadow(color: .black.opacity(0.18), radius: 1.5, x: 0, y: 1)
                .padding(.vertical, 6)
                .padding(.horizontal, 4)
                .frame(height: height)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Square checkbox row (Android CheckBox).
struct CheckRow: View {
    let title: String
    @Binding var isOn: Bool

    var body: some View {
        Button { isOn.toggle() } label: {
            HStack(spacing: 12) {
                Image(systemName: isOn ? "checkmark.square.fill" : "square")
                    .font(.system(size: 22))
                    .foregroundStyle(isOn ? Theme.purple : Theme.muted)
                Text(title).font(.system(size: 15)).foregroundStyle(Theme.ink)
                Spacer()
            }
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct Gap: View {
    let h: CGFloat
    init(_ h: CGFloat) { self.h = h }
    var body: some View { Color.clear.frame(height: h) }
}
