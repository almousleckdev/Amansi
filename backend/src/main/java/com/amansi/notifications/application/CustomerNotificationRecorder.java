package com.amansi.notifications.application;

import com.amansi.booking.application.BookingReminderDue;
import com.amansi.booking.application.BookingStatusChanged;
import com.amansi.booking.application.BookingTableChanged;
import com.amansi.booking.application.BookingUnanswered;
import com.amansi.booking.application.PartyMoved;
import com.amansi.booking.application.TableOpened;
import com.amansi.booking.domain.BookingReminder;
import com.amansi.cartordering.application.OrderPartiesQuery;
import com.amansi.cartordering.application.OrderStatusChanged;
import com.amansi.cartordering.application.OrderUnanswered;
import com.amansi.cartordering.application.TableVisitQuery;
import com.amansi.customeridentity.application.CustomerBlocked;
import com.amansi.customeridentity.application.CustomerUnblocked;
import com.amansi.deliverydispatch.application.DeliveryMilestone;
import com.amansi.deliverydispatch.application.DeliveryMilestoneReached;
import com.amansi.deliverydispatch.application.DeliveryRiderReleased;
import com.amansi.notifications.domain.Notification;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.paymentscommission.application.PaymentRefunded;
import com.amansi.referrals.application.ReferralJoined;
import com.amansi.referrals.application.ReferralRewarded;
import com.amansi.referrals.application.ReferralUnlocked;
import com.amansi.reviews.application.ReviewReplied;
import com.amansi.reviews.application.VisitReviewAsked;
import com.amansi.storefront.application.RestaurantNews;
import com.amansi.storefront.domain.NewsKind;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.util.HashMap;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import java.util.stream.Collectors;

@Component
class CustomerNotificationRecorder {

    private final NotificationPublisher notifications;
    private final OrderPartiesQuery orders;
    private final TableVisitQuery tables;
    private final Clock clock;

    CustomerNotificationRecorder(NotificationPublisher notifications, OrderPartiesQuery orders, TableVisitQuery tables, Clock clock) {
        this.tables = tables;
        this.notifications = notifications;
        this.orders = orders;
        this.clock = clock;
    }

    @ApplicationModuleListener
    void on(OrderStatusChanged event) {
        orderType(event).ifPresent(type -> {
            var params = new HashMap<String, String>();
            params.put("orderReference", event.reference());
            if (event.orderId() != null) {
                params.put("orderId", event.orderId().toString());
            }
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
    void on(BookingTableChanged event) {
        record(event.customerId(), NotificationType.BOOKING_TABLE_CHANGED, Map.of(
            "bookingId", event.bookingId().toString(), "businessName", event.businessName(),
            "locationName", event.locationName(), "startsAt", event.startsAt().toString(),
            "tables", event.tables().stream().map(String::valueOf).collect(Collectors.joining(", "))));
    }

    @ApplicationModuleListener
    void on(BookingUnanswered event) {
        record(event.customerId(), NotificationType.BOOKING_UNANSWERED, Map.of(
            "businessName", event.businessName(), "locationName", event.locationName(),
            "startsAt", event.startsAt().toString()));
    }

    @ApplicationModuleListener
    void on(PartyMoved event) {
        var type = switch (event.step()) {
            case PROPOSED -> NotificationType.PARTY_PROPOSED;
            case DECLINED -> NotificationType.PARTY_DECLINED;
            case UNANSWERED -> NotificationType.PARTY_UNANSWERED;
            case ASKED, STILL_WAITING, ACCEPTED, CANCELLED -> null;
        };
        if (type != null) {
            var params = new HashMap<>(Map.of(
                "partyId", event.partyId().toString(), "businessName", event.businessName(),
                "locationName", event.locationName(), "startsAt", event.startsAt().toString(),
                "partySize", Integer.toString(event.partySize())));
            if (event.reason() != null) {
                params.put("reason", event.reason());
            }
            record(event.customerId(), type, params);
        }
    }

    @ApplicationModuleListener
    void on(TableOpened event) {
        record(event.customerId(), NotificationType.TABLE_OPENED, Map.of(
            "locationId", event.locationId().toString(), "businessName", event.businessName(),
            "locationName", event.locationName(), "startsAt", event.startsAt().toString(),
            "partySize", Integer.toString(event.partySize())));
    }

    @ApplicationModuleListener
    void on(BookingReminderDue event) {
        var customerId = event.customerId();
        if (event.reminder() != BookingReminder.DAY_BEFORE || customerId == null) {
            return;
        }
        record(customerId, NotificationType.BOOKING_TOMORROW, Map.of(
            "bookingId", event.bookingId().toString(), "businessName", event.businessName(),
            "locationName", event.locationName(), "startsAt", event.startsAt().toString(),
            "partySize", Integer.toString(event.partySize())));
    }

    @ApplicationModuleListener
    void on(DeliveryMilestoneReached event) {
        record(event.customerId(), milestoneType(event.milestone()), Map.of(
            "orderReference", event.orderReference(), "orderId", event.orderId().toString()));
    }

    @ApplicationModuleListener
    void on(PaymentRefunded event) {
        var visitId = tables.visitOf(event.orderId());
        record(event.customerId(), NotificationType.ORDER_REFUNDED, Map.of(
            visitId.isPresent() ? "visitId" : "orderId", visitId.orElse(event.orderId()).toString(),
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
    void on(VisitReviewAsked event) {
        record(event.customerId(), NotificationType.VISIT_REVIEW_ASKED, Map.of(
            "visitToReviewId", event.visitId().toString(), "businessName", event.businessName()));
    }

    @ApplicationModuleListener
    void on(ReviewReplied event) {
        record(event.customerId(), NotificationType.REVIEW_REPLY, Map.of("reviewId", event.reviewId().toString()));
    }

    @ApplicationModuleListener
    void on(OrderUnanswered event) {
        record(event.customerId(), NotificationType.ORDER_CANCELLED_NO_ANSWER, Map.of(
            "orderId", event.orderId().toString(), "orderReference", event.reference(),
            "businessName", event.businessName()));
    }

    @ApplicationModuleListener
    void on(DeliveryRiderReleased event) {
        orders.find(event.orderId()).ifPresent(order -> record(order.customerId(), NotificationType.RIDER_CHANGED, Map.of(
            "orderId", event.orderId().toString(), "orderReference", order.reference())));
    }

    @ApplicationModuleListener
    void on(CustomerBlocked event) {
        record(event.customerId(), NotificationType.CUSTOMER_BLOCKED, Map.of("reason", event.reason()));
    }

    @ApplicationModuleListener
    void on(CustomerUnblocked event) {
        record(event.customerId(), NotificationType.CUSTOMER_UNBLOCKED, Map.of());
    }

    @ApplicationModuleListener
    void on(RestaurantNews news) {
        var params = new HashMap<>(Map.of("locationId", news.locationId().toString(), "businessName", news.businessName()));
        if (news.promotionName() != null) {
            params.put("promotionName", news.promotionName());
        }
        record(news.customerId(), newsType(news.kind()), params);
    }

    private static NotificationType newsType(NewsKind kind) {
        return switch (kind) {
            case OPENING -> NotificationType.RESTAURANT_OPENED_NEARBY;
            case PROMOTION -> NotificationType.PROMOTION_NEARBY;
        };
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
