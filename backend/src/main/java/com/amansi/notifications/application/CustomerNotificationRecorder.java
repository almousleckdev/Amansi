package com.amansi.notifications.application;

import com.amansi.booking.application.BookingStatusChanged;
import com.amansi.cartordering.application.OrderStatusChanged;
import com.amansi.deliverydispatch.application.DeliveryMilestone;
import com.amansi.deliverydispatch.application.DeliveryMilestoneReached;
import com.amansi.paymentscommission.application.PaymentRefunded;
import com.amansi.notifications.domain.Notification;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.referrals.application.ReferralJoined;
import com.amansi.referrals.application.ReferralRewarded;
import com.amansi.referrals.application.ReferralUnlocked;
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

    private final NotificationPublisher notifications;
    private final Clock clock;

    CustomerNotificationRecorder(NotificationPublisher notifications, Clock clock) {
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
    void on(DeliveryMilestoneReached event) {
        record(event.customerId(), milestoneType(event.milestone()), Map.of(
            "orderReference", event.orderReference(), "orderId", event.orderId().toString()));
    }

    @ApplicationModuleListener
    void on(PaymentRefunded event) {
        record(event.customerId(), NotificationType.ORDER_REFUNDED, Map.of(
            "orderId", event.orderId().toString(),
            "amountMinorUnits", Long.toString(event.amount().amountMinorUnits()),
            "currency", event.amount().currency().name()));
    }

    @ApplicationModuleListener
    void on(ReferralUnlocked event) {
        record(event.customerId(), NotificationType.REFERRAL_UNLOCKED, Map.of());
    }

    @ApplicationModuleListener
    void on(ReferralJoined event) {
        record(event.inviterCustomerId(), NotificationType.REFERRAL_JOINED, Map.of("referralId", event.referralId().toString()));
    }

    @ApplicationModuleListener
    void on(ReferralRewarded event) {
        record(event.beneficiaryCustomerId(), NotificationType.REFERRAL_REWARDED, Map.of(
            "referralId", event.referralId().toString(), "side", event.side().name(), "couponCode", event.couponCode()));
    }

    @ApplicationModuleListener
    void on(ReviewReplied event) {
        record(event.customerId(), NotificationType.REVIEW_REPLY, Map.of("reviewId", event.reviewId().toString()));
    }

    private static NotificationType milestoneType(DeliveryMilestone milestone) {
        return switch (milestone) {
            case RIDER_ASSIGNED -> NotificationType.RIDER_ASSIGNED;
            case ARRIVED_AT_RESTAURANT -> NotificationType.RIDER_AT_RESTAURANT;
            case PICKED_UP -> NotificationType.ORDER_PICKED_UP;
            case ARRIVED_AT_CUSTOMER -> NotificationType.RIDER_ARRIVED;
        };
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
        notifications.publish(Notification.create(customerId, type, params, clock.instant()));
    }
}
