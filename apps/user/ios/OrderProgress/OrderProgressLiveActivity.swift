import ActivityKit
import SwiftUI
import WidgetKit

struct OrderProgressLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: OrderProgressAttributes.self) { context in
            OrderProgressLockScreen(state: context.state)
                .widgetURL(context.attributes.link)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.center) {
                    OrderProgressText(state: context.state)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    OrderProgressTrack(state: context.state)
                }
            } compactLeading: {
                OrderProgressStageIcon(state: context.state)
            } compactTrailing: {
                Text("\(context.state.percent) %")
                    .font(.caption2)
                    .foregroundStyle(Color("Accent"))
            } minimal: {
                OrderProgressStageIcon(state: context.state)
            }
            .widgetURL(context.attributes.link)
            .keylineTint(Color("Accent"))
        }
    }
}
