package com.amansi.notifications.application;

import com.amansi.cartordering.application.OrderPartiesQuery;
import com.amansi.cartordering.application.OrderReachedCustomer;
import com.amansi.cartordering.application.OrderUnanswered;
import com.amansi.deliverydispatch.application.DeliveryMilestone;
import com.amansi.deliverydispatch.application.DeliveryMilestoneReached;
import com.amansi.deliverydispatch.application.DeliveryRiderReleased;
import com.amansi.deliverydispatch.application.DispatchFailed;
import com.amansi.notifications.domain.Notification;
import com.amansi.notifications.domain.NotificationType;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@Component
class RestaurantDeliveryNotificationRecorder {

    private final NotificationPublisher notifications;
    private final OrderPartiesQuery orders;
    private final Clock clock;

    RestaurantDeliveryNotificationRecorder(NotificationPublisher notifications, OrderPartiesQuery orders, Clock clock) {
        this.notifications = notifications;
        this.orders = orders;
        this.clock = clock;
    }

    @ApplicationModuleListener
    void on(DeliveryMilestoneReached event) {
        typeOf(event.milestone()).ifPresent(type -> recordForRestaurant(event.orderId(), type));
    }

    @ApplicationModuleListener
    void on(DeliveryRiderReleased event) {
        recordForRestaurant(event.orderId(), NotificationType.ORDER_RIDER_LEFT);
    }

    @ApplicationModuleListener
    void on(DispatchFailed event) {
        record(event.businessId(), event.orderId(), event.orderReference(), NotificationType.ORDER_RIDER_NOT_FOUND);
    }

    @ApplicationModuleListener
    void on(OrderReachedCustomer event) {
        record(event.businessId(), event.orderId(), event.reference(), NotificationType.ORDER_REACHED_CUSTOMER);
    }

    @ApplicationModuleListener
    void on(OrderUnanswered event) {
        record(event.businessId(), event.orderId(), event.reference(), NotificationType.ORDER_UNANSWERED);
    }

    private static Optional<NotificationType> typeOf(DeliveryMilestone milestone) {
        return switch (milestone) {
            case RIDER_ASSIGNED -> Optional.of(NotificationType.ORDER_RIDER_ASSIGNED);
            case ARRIVED_AT_RESTAURANT -> Optional.of(NotificationType.ORDER_RIDER_AT_RESTAURANT);
            case PICKED_UP -> Optional.of(NotificationType.ORDER_HANDED_TO_RIDER);
            case ARRIVED_AT_CUSTOMER -> Optional.empty();
        };
    }

    private void recordForRestaurant(UUID orderId, NotificationType type) {
        orders.find(orderId).ifPresent(order -> record(order.businessId(), orderId, order.reference(), type));
    }

    private void record(UUID businessId, UUID orderId, String reference, NotificationType type) {
        notifications.publish(Notification.create(
            businessId, type, Map.of("orderId", orderId.toString(), "orderReference", reference), clock.instant()));
    }
}
