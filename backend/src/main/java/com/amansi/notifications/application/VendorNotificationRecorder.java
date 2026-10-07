package com.amansi.notifications.application;

import com.amansi.booking.application.BookingRequested;
import com.amansi.cartordering.application.OrderCancelledByCustomer;
import com.amansi.cartordering.application.OrderPaid;
import com.amansi.notifications.domain.Notification;
import com.amansi.notifications.domain.NotificationRepository;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.reviews.application.ReviewReceived;
import com.amansi.vendormanagement.application.SubscriptionLapsed;
import com.amansi.vendormanagement.application.SubscriptionPaymentRecorded;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.util.Map;
import java.util.UUID;

@Component
class VendorNotificationRecorder {

    private final NotificationRepository notifications;
    private final Clock clock;

    VendorNotificationRecorder(NotificationRepository notifications, Clock clock) {
        this.notifications = notifications;
        this.clock = clock;
    }

    @ApplicationModuleListener
    void on(OrderPaid event) {
        record(event.businessId(), NotificationType.NEW_ORDER, Map.of("orderReference", event.reference()));
    }

    @ApplicationModuleListener
    void on(OrderCancelledByCustomer event) {
        record(event.businessId(), NotificationType.ORDER_CANCELLED_BY_CUSTOMER, Map.of(
            "orderReference", event.reference(), "reason", event.reason()));
    }

    @ApplicationModuleListener
    void on(BookingRequested event) {
        record(event.businessId(), NotificationType.NEW_BOOKING_REQUEST, Map.of(
            "locationName", event.locationName(), "startsAt", event.startsAt().toString(),
            "partySize", Integer.toString(event.partySize())));
    }

    @ApplicationModuleListener
    void on(ReviewReceived event) {
        record(event.businessId(), NotificationType.REVIEW_RECEIVED, Map.of("rating", Integer.toString(event.rating())));
    }

    @ApplicationModuleListener
    void on(SubscriptionLapsed event) {
        record(event.businessId(), NotificationType.SUBSCRIPTION_LAPSED, Map.of());
    }

    @ApplicationModuleListener
    void on(SubscriptionPaymentRecorded event) {
        record(event.businessId(), NotificationType.SUBSCRIPTION_PAYMENT_RECORDED, Map.of("months", Integer.toString(event.months())));
    }

    private void record(UUID businessId, NotificationType type, Map<String, String> params) {
        notifications.insert(Notification.create(businessId, type, params, clock.instant()));
    }
}
