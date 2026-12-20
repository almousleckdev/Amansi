package com.amansi.deliverydispatch.infrastructure;

import com.amansi.deliverydispatch.domain.TrackingEndedEvent;
import com.amansi.deliverydispatch.domain.TrackingEvent;
import com.amansi.deliverydispatch.domain.TrackingPositionEvent;
import com.amansi.deliverydispatch.domain.TrackingPublisher;
import com.amansi.deliverydispatch.domain.TrackingStatusEvent;
import com.amansi.deliverydispatch.domain.TrackingTopic;
import com.amansi.platform.realtime.RealtimeBroadcaster;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;
import tools.jackson.databind.ObjectMapper;

import java.util.List;

@Component
class BroadcastTrackingPublisher implements TrackingPublisher {

    private static final Logger LOG = LoggerFactory.getLogger(BroadcastTrackingPublisher.class);

    private final RealtimeBroadcaster broadcaster;
    private final ObjectMapper mapper;

    BroadcastTrackingPublisher(RealtimeBroadcaster broadcaster, ObjectMapper mapper) {
        this.broadcaster = broadcaster;
        this.mapper = mapper;
    }

    @Override
    public void publish(TrackingEvent event) {
        try {
            broadcaster.broadcast(List.of(TrackingTopic.of(event.deliveryId())), mapper.writeValueAsString(payloadOf(event)));
        } catch (RuntimeException failure) {
            LOG.warn("a tracking event for delivery {} could not be published", event.deliveryId(), failure);
        }
    }

    private static TrackingEventPayload payloadOf(TrackingEvent event) {
        return switch (event) {
            case TrackingPositionEvent position -> new TrackingEventPayload(
                "POSITION", position.deliveryId(), position.point().latitude(), position.point().longitude(),
                position.accuracyMeters(), position.headingDegrees(), position.speedMetersPerSecond(),
                position.recordedAt(), null, null, null);
            case TrackingStatusEvent status -> new TrackingEventPayload(
                "STATUS", status.deliveryId(), null, null, null, null, null, null, status.status().name(), null,
                status.occurredAt());
            case TrackingEndedEvent ended -> new TrackingEventPayload(
                "ENDED", ended.deliveryId(), null, null, null, null, null, null, null, ended.reason().name(),
                ended.occurredAt());
        };
    }
}
