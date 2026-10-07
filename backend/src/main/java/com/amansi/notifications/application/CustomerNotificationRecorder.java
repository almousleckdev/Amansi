package com.amansi.notifications.application;

import com.amansi.booking.application.BookingStatusChanged;
import com.amansi.cartordering.application.OrderStatusChanged;
import com.amansi.notifications.domain.Notification;
import com.amansi.notifications.domain.NotificationRepository;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.reviews.application.ReviewReplied;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.util.HashMap;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@Component
class CustomerNotificationRecorder {

    private final NotificationRepository notifications;
    private final Clock clock;

    CustomerNotificationRecorder(NotificationRepository notifications, Clock clock) {
        this.notifications = notifications;
        this.clock = clock;
    }

    @ApplicationModuleListener
    void on(OrderStatusChanged event) {
        orderType(event).ifPresent(type -> {
            var params = new HashMap<String, String>();
            params.put("orderReference", event.reference());
            params.put("businessName", event.businessName());
            if (event.reason() != null) {
                params.put("reason", event.reason());
            }
            record(event.customerId(), type, params);
        });
    }

    @ApplicationModuleListener
    void on(BookingStatusChanged event) {
        bookingType(event).ifPresent(type -> {
            var params = new HashMap<String, String>();
            params.put("businessName", event.businessName());
            params.put("locationName", event.locationName());
            params.put("startsAt", event.startsAt().toString());
            if (event.reason() != null) {
                params.put("reason", event.reason());
            }
            record(event.customerId(), type, params);
        });
    }

    @ApplicationModuleListener
    void on(ReviewReplied event) {
        record(event.customerId(), NotificationType.REVIEW_REPLY, Map.of("reviewId", event.reviewId().toString()));
    }

    private static Optional<NotificationType> orderType(OrderStatusChanged event) {
        return switch (event.status()) {
            case ACCEPTED -> Optional.of(NotificationType.ORDER_ACCEPTED);
            case REJECTED -> Optional.of(NotificationType.ORDER_REJECTED);
            case PREPARING -> Optional.of(NotificationType.ORDER_PREPARING);
            case READY_FOR_PICKUP -> Optional.of(NotificationType.ORDER_READY);
            case DELIVERED -> Optional.of(NotificationType.ORDER_DELIVERED);
            case CANCELLED -> Optional.of(NotificationType.ORDER_CANCELLED_BY_RESTAURANT);
            default -> Optional.empty();
        };
    }

    private static Optional<NotificationType> bookingType(BookingStatusChanged event) {
        return switch (event.status()) {
            case ACCEPTED -> Optional.of(NotificationType.BOOKING_ACCEPTED);
            case DECLINED -> Optional.of(NotificationType.BOOKING_DECLINED);
            case CANCELLED -> Optional.of(NotificationType.BOOKING_CANCELLED_BY_RESTAURANT);
            default -> Optional.empty();
        };
    }

    private void record(UUID customerId, NotificationType type, Map<String, String> params) {
        notifications.insert(Notification.create(customerId, type, params, clock.instant()));
    }
}
