import ActivityKit
import SwiftUI
import WidgetKit

@main
struct INSLiveActivityBundle: WidgetBundle {
    var body: some Widget { INSLiveActivity() }
}

struct INSLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for:INSActivityAttributes.self) { context in
            let data = ActivityPresentation(state:context.state,stale:compatStale(context))
            LiveNavigationCard(data:data)
                .activityBackgroundTint(Color.rayCard.opacity(0.96))
                .activitySystemActionForegroundColor(Color.rayAccent)
        } dynamicIsland: { context in
            let data = ActivityPresentation(state:context.state,stale:compatStale(context))
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) { data.badge.padding(.leading,4) }
                DynamicIslandExpandedRegion(.trailing) { data.timer.padding(.trailing,4) }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(spacing:10) {
                        ActivityBearing(data:data)
                        ActivityMetrics(data:data)
                    }.padding(.horizontal,6).padding(.vertical,6)
                }
            } compactLeading: {
                data.compactLeading
            } compactTrailing: {
                data.compactTrailing
            } minimal: {
                data.symbol.foregroundStyle(data.tint).accessibilityLabel(data.status+" "+data.direction)
            }.keylineTint(Color.rayAccent.opacity(0.38))
        }
    }
}

private func compatStale(_ context: ActivityViewContext<INSActivityAttributes>) -> Bool {
    if #available(iOS 16.2, *) { return context.isStale }
    return false
}
