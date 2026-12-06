import WidgetKit
import SwiftUI
import ActivityKit
import AlarmKit

@main
struct ShiftoraWidgetBundle: WidgetBundle {
    var body: some Widget {
        ShiftoraAlarmLiveActivity()
    }
}

private let purple = Color(red: 0x6B / 255, green: 0x56 / 255, blue: 0x8D / 255)

/// Lock screen / Dynamic Island presentation of a ringing or snoozed Shiftora alarm.
struct ShiftoraAlarmLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: AlarmAttributes<ShiftAlarmMetadata>.self) { context in
            HStack(spacing: 12) {
                Image(systemName: "alarm.fill").font(.title2).foregroundStyle(purple)
                VStack(alignment: .leading, spacing: 2) {
                    Text("SHIFTORA").font(.caption.bold()).foregroundStyle(purple)
                    Text(context.attributes.metadata?.title ?? "Shiftora").font(.headline)
                }
                Spacer()
                StateText(state: context.state).font(.title2.monospacedDigit().bold())
            }
            .padding()
            .activityBackgroundTint(Color(red: 0.96, green: 0.95, blue: 0.98))
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "alarm.fill").foregroundStyle(purple)
                }
                DynamicIslandExpandedRegion(.center) {
                    Text(context.attributes.metadata?.title ?? "Shiftora").font(.headline)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    StateText(state: context.state).monospacedDigit()
                }
            } compactLeading: {
                Image(systemName: "alarm.fill").foregroundStyle(purple)
            } compactTrailing: {
                StateText(state: context.state).monospacedDigit().frame(maxWidth: 52)
            } minimal: {
                Image(systemName: "alarm.fill").foregroundStyle(purple)
            }
        }
    }
}

private struct StateText: View {
    let state: AlarmPresentationState

    var body: some View {
        switch state.mode {
        case .countdown(let countdown):
            Text(timerInterval: Date.now...max(Date.now, countdown.fireDate), countsDown: true)
        default:
            Image(systemName: "bell.and.waves.left.and.right.fill")
        }
    }
}
