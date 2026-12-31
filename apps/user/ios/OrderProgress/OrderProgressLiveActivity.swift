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
                    if let countdown = context.state.countdown {
                        OrderProgressCountdown(interval: countdown).font(.title2.bold())
                    } else if !context.state.isBooking {
                        OrderProgressTrack(state: context.state)
                    }
                }
            } compactLeading: {
                OrderProgressStageIcon(state: context.state)
            } compactTrailing: {
                OrderProgressCompact(state: context.state)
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
