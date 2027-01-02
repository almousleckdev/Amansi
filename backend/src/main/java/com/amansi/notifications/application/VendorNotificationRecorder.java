package com.amansi.notifications.application;

import com.amansi.booking.application.BookingCancelledByCustomer;
import com.amansi.booking.application.BookingConfirmedByCustomer;
import com.amansi.booking.application.BookingDaySummary;
import com.amansi.booking.application.BookingReminderDue;
import com.amansi.booking.application.BookingRequested;
import com.amansi.booking.application.BookingRevisedByCustomer;
import com.amansi.booking.application.BookingStillWaiting;
import com.amansi.booking.application.PartyMoved;
import com.amansi.cartordering.application.OrderCancelledByCustomer;
import com.amansi.cartordering.application.OrderPaid;
import com.amansi.notifications.domain.Notification;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.reviews.application.ReviewReceived;
import com.amansi.vendormanagement.application.SubscriptionDueSoon;
import com.amansi.vendormanagement.application.SubscriptionLapsed;
import com.amansi.vendormanagement.application.SubscriptionOverdue;
import com.amansi.vendormanagement.application.SubscriptionPaymentRecorded;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.time.Instant;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

@Component
class VendorNotificationRecorder {

    private final NotificationPublisher notifications;
    private final OrderRingService rings;
    private final Clock clock;

    VendorNotificationRecorder(NotificationPublisher notifications, OrderRingService rings, Clock clock) {
        this.notifications = notifications;
        this.rings = rings;
        this.clock = clock;
    }

    @ApplicationModuleListener
    void on(OrderPaid event) {
        rings.announce(
            event.businessId(), event.orderId(), NotificationType.NEW_ORDER, Map.of("orderReference", event.reference()));
    }

    @ApplicationModuleListener
    void on(OrderCancelledByCustomer event) {
        var params = new HashMap<String, String>();
        params.put("orderReference", event.reference());
        params.put("reason", event.reason());
        if (event.orderId() != null) {
            params.put("orderId", event.orderId().toString());
        }
        record(event.businessId(), NotificationType.ORDER_CANCELLED_BY_CUSTOMER, params);
    }

    @ApplicationModuleListener
    void on(BookingRequested event) {
        record(event.businessId(), NotificationType.NEW_BOOKING_REQUEST, bookingParams(event.locationName(), event.startsAt(), event.partySize()));
    }

    @ApplicationModuleListener
    void on(BookingStillWaiting event) {
        record(event.businessId(), NotificationType.BOOKING_STILL_WAITING, bookingParams(event.locationName(), event.startsAt(), event.partySize()));
    }

    @ApplicationModuleListener
    void on(BookingRevisedByCustomer event) {
        record(event.businessId(), NotificationType.BOOKING_CHANGED_BY_CUSTOMER, bookingParams(event.locationName(), event.startsAt(), event.partySize()));
    }

    @ApplicationModuleListener
    void on(BookingCancelledByCustomer event) {
        record(event.businessId(), NotificationType.BOOKING_CANCELLED_BY_CUSTOMER, bookingParams(event.locationName(), event.startsAt(), event.partySize()));
    }

    @ApplicationModuleListener
    void on(BookingConfirmedByCustomer event) {
        record(event.businessId(), NotificationType.BOOKING_CONFIRMED_BY_CUSTOMER,
            bookingParams(event.locationName(), event.startsAt(), event.partySize()));
    }

    @ApplicationModuleListener
    void on(BookingDaySummary event) {
        record(event.businessId(), NotificationType.BOOKING_DAY_SUMMARY, Map.of(
            "locationName", event.locationName(), "bookings", Integer.toString(event.bookings()),
            "guests", Integer.toString(event.guests()), "startsAt", event.firstStartsAt().toString()));
    }

    @ApplicationModuleListener
    void on(BookingReminderDue event) {
        var params = bookingParams(event.locationName(), event.startsAt(), event.partySize());
        switch (event.reminder()) {
            case RESTAURANT_ONE_HOUR -> record(event.businessId(), NotificationType.BOOKING_IN_ONE_HOUR, params);
            case RESTAURANT_ATTENDANCE -> record(event.businessId(), NotificationType.BOOKING_ATTENDANCE_DUE, params);
            default -> { }
        }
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

    @ApplicationModuleListener
    void on(SubscriptionDueSoon event) {
        record(event.businessId(), NotificationType.SUBSCRIPTION_DUE_SOON, Map.of("dueAt", event.dueAt().toString()));
    }

    @ApplicationModuleListener
    void on(SubscriptionOverdue event) {
        record(event.businessId(), NotificationType.SUBSCRIPTION_OVERDUE, Map.of("suspendedAt", event.suspendedAt().toString()));
    }

    @ApplicationModuleListener
    void on(PartyMoved event) {
        var type = switch (event.step()) {
            case ASKED -> NotificationType.PARTY_REQUESTED;
            case STILL_WAITING -> NotificationType.PARTY_STILL_WAITING;
            case ACCEPTED -> NotificationType.PARTY_ACCEPTED;
            case CANCELLED -> NotificationType.PARTY_CANCELLED;
            case PROPOSED, DECLINED, UNANSWERED -> null;
        };
        if (type != null) {
            var params = new HashMap<>(bookingParams(event.locationName(), event.startsAt(), event.partySize()));
            params.put("partyId", event.partyId().toString());
            record(event.businessId(), type, params);
        }
    }

    private static Map<String, String> bookingParams(String locationName, Instant startsAt, int partySize) {
        return Map.of("locationName", locationName, "startsAt", startsAt.toString(), "partySize", Integer.toString(partySize));
    }

    private void record(UUID businessId, NotificationType type, Map<String, String> params) {
        notifications.publish(Notification.create(businessId, type, params, clock.instant()));
    }
}
