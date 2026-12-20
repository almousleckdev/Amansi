package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DeliveryTask;
import com.amansi.deliverydispatch.domain.DriverFix;
import com.amansi.deliverydispatch.domain.TrackingEndReason;
import com.amansi.deliverydispatch.domain.TrackingEndedEvent;
import com.amansi.deliverydispatch.domain.TrackingPositionEvent;
import com.amansi.deliverydispatch.domain.TrackingPublisher;
import com.amansi.deliverydispatch.domain.TrackingStatusEvent;
import com.amansi.platform.transaction.AfterCommit;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.util.UUID;

@Component
class TrackingBroadcaster {

    private final TrackingPublisher publisher;
    private final AfterCommit afterCommit;
    private final Clock clock;

    TrackingBroadcaster(TrackingPublisher publisher, AfterCommit afterCommit, Clock clock) {
        this.publisher = publisher;
        this.afterCommit = afterCommit;
        this.clock = clock;
    }

    void positionAccepted(UUID deliveryId, DriverFix fix) {
        publisher.publish(new TrackingPositionEvent(
            deliveryId, fix.point(), fix.accuracyMeters(), fix.headingDegrees(), fix.speedMetersPerSecond(),
            fix.recordedAt()));
    }

    void statusChanged(DeliveryTask task) {
        var now = clock.instant();
        var deliveryId = task.id();
        var status = task.status();
        afterCommit.run(() -> {
            publisher.publish(new TrackingStatusEvent(deliveryId, status, now));
            TrackingEndReason.of(status).ifPresent(reason -> publisher.publish(new TrackingEndedEvent(deliveryId, reason, now)));
        });
    }
}
