package com.amansi.notifications.application;

import com.amansi.notifications.domain.Notification;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.promotions.application.VendorOfferReviewed;
import com.amansi.vendormanagement.application.VendorApplicationApproved;
import com.amansi.vendormanagement.application.VendorApplicationRejected;
import com.amansi.vendormanagement.application.VendorBusinessDeactivated;
import com.amansi.vendormanagement.application.VendorBusinessReactivated;
import com.amansi.vendormanagement.application.VendorBusinessSuspended;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.util.Map;
import java.util.Objects;
import java.util.UUID;

@Component
class RestaurantAccountNotificationRecorder {

    private final NotificationPublisher notifications;
    private final Clock clock;

    RestaurantAccountNotificationRecorder(NotificationPublisher notifications, Clock clock) {
        this.notifications = notifications;
        this.clock = clock;
    }

    @ApplicationModuleListener
    void on(VendorApplicationApproved event) {
        record(event.businessId(), NotificationType.BUSINESS_APPROVED, Map.of());
    }

    @ApplicationModuleListener
    void on(VendorApplicationRejected event) {
        record(event.businessId(), NotificationType.BUSINESS_REJECTED, Map.of("reason", event.reason()));
    }

    @ApplicationModuleListener
    void on(VendorBusinessSuspended event) {
        record(event.businessId(), NotificationType.BUSINESS_SUSPENDED, Map.of("reason", event.reason()));
    }

    @ApplicationModuleListener
    void on(VendorBusinessReactivated event) {
        record(event.businessId(), NotificationType.BUSINESS_REACTIVATED, Map.of());
    }

    @ApplicationModuleListener
    void on(VendorBusinessDeactivated event) {
        record(event.businessId(), NotificationType.BUSINESS_DEACTIVATED, Map.of("reason", event.reason()));
    }

    @ApplicationModuleListener
    void on(VendorOfferReviewed event) {
        if (event.approved()) {
            record(event.businessId(), NotificationType.OFFER_APPROVED, Map.of(
                "kind", event.kind().name(), "offerName", event.offerName()));
            return;
        }
        record(event.businessId(), NotificationType.OFFER_REJECTED, Map.of(
            "kind", event.kind().name(), "offerName", event.offerName(), "reason", Objects.requireNonNullElse(event.reason(), "")));
    }

    private void record(UUID businessId, NotificationType type, Map<String, String> params) {
        notifications.publish(Notification.create(businessId, type, params, clock.instant()));
    }
}
