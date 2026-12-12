import WidgetKit
import SwiftUI
import ActivityKit

@main
struct RepWidgetBundle: WidgetBundle {
    var body: some Widget { WorkoutLiveActivity() }
}

struct TimerText: View {
    let st: WorkoutAttributes.ContentState
    var body: some View {
        if let e = st.timerEnd, e > Date() {
            Text(timerInterval: Date()...e, countsDown: true)
                .monospacedDigit().font(.title2.bold()).frame(width: 72, alignment: .trailing)
        } else {
            Text(st.label).font(.title3.bold())
        }
    }
}

struct LockView: View {
    let st: WorkoutAttributes.ContentState
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack { Text(st.exercise).font(.headline); Spacer(); TimerText(st: st) }
            Text(st.detail).font(.subheadline).foregroundColor(.secondary)
            ProgressView(value: st.progress).tint(Color(red: 0.48, green: 0.55, blue: 1))
        }
        .padding()
    }
}

struct WorkoutLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: WorkoutAttributes.self) { ctx in
            LockView(st: ctx.state).activityBackgroundTint(Color.black.opacity(0.85))
        } dynamicIsland: { ctx in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) { Text(ctx.state.label).font(.headline) }
                DynamicIslandExpandedRegion(.trailing) { TimerText(st: ctx.state) }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(ctx.state.exercise).font(.headline)
                        Text(ctx.state.detail).font(.caption).foregroundColor(.secondary)
                    }
                }
            } compactLeading: {
                Image(systemName: "flame.fill")
            } compactTrailing: {
                TimerText(st: ctx.state)
            } minimal: {
                Image(systemName: "flame.fill")
            }
        }
    }
}
