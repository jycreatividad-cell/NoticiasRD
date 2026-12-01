import ActivityKit
import AlarmKit
import SwiftUI
import WidgetKit

@main
struct AlarmaWidgetBundle: WidgetBundle {
    var body: some Widget { AlarmaLiveActivity() }
}

/// Pantalla bloqueada y Dynamic Island mientras la alarma está pospuesta.
struct AlarmaLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: AlarmAttributes<AlarmData>.self) { context in
            HStack {
                Text(context.attributes.metadata?.emoji ?? "⏰").font(.largeTitle)
                VStack(alignment: .leading) {
                    Text(context.attributes.metadata?.label ?? "Alarma").font(.headline)
                    status(context.state)
                }
                Spacer()
            }
            .padding()
            .tint(context.attributes.tintColor)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Text(context.attributes.metadata?.emoji ?? "⏰").font(.title)
                }
                DynamicIslandExpandedRegion(.center) {
                    Text(context.attributes.metadata?.label ?? "Alarma")
                }
                DynamicIslandExpandedRegion(.bottom) { status(context.state) }
            } compactLeading: {
                Image(systemName: "alarm.fill").foregroundStyle(context.attributes.tintColor)
            } compactTrailing: {
                status(context.state).frame(maxWidth: 50)
            } minimal: {
                Image(systemName: "alarm.fill").foregroundStyle(context.attributes.tintColor)
            }
        }
    }

    @ViewBuilder
    private func status(_ state: AlarmPresentationState) -> some View {
        switch state.mode {
        case .countdown(let c):
            Text(timerInterval: Date.now...c.fireDate, countsDown: true).monospacedDigit()
        case .paused:
            Text("En pausa")
        default:
            Text("Sonando")
        }
    }
}
