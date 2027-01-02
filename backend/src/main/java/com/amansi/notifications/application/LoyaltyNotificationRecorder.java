package com.amansi.notifications.application;

import com.amansi.loyalty.application.GiftEndsSoon;
import com.amansi.loyalty.application.GiftWon;
import com.amansi.notifications.domain.Notification;
import com.amansi.notifications.domain.NotificationType;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.time.Instant;
import java.util.Map;
import java.util.UUID;

@Component
class LoyaltyNotificationRecorder {

    private final NotificationPublisher notifications;
    private final Clock clock;

    LoyaltyNotificationRecorder(NotificationPublisher notifications, Clock clock) {
        this.notifications = notifications;
        this.clock = clock;
    }

    @ApplicationModuleListener
    void on(GiftWon event) {
        record(event.customerId(), NotificationType.LOYALTY_GIFT_WON, event.businessName(), event.dishName(),
            event.expiresAt());
    }

    @ApplicationModuleListener
    void on(GiftEndsSoon event) {
        record(event.customerId(), NotificationType.LOYALTY_GIFT_ENDS_SOON, event.businessName(), event.dishName(),
            event.expiresAt());
    }

    private void record(
            UUID customerId, NotificationType type, String businessName, String dishName, Instant expiresAt) {
        notifications.publish(Notification.create(
            customerId, type,
            Map.of("businessName", businessName, "dishName", dishName, "expiresAt", expiresAt.toString()),
            clock.instant()));
    }
}
