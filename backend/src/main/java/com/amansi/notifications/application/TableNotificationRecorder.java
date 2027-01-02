package com.amansi.notifications.application;

import com.amansi.cartordering.application.TableBillPaid;
import com.amansi.cartordering.application.TableCashAsked;
import com.amansi.cartordering.application.TableJoinAnswered;
import com.amansi.cartordering.application.TableJoinAsked;
import com.amansi.cartordering.application.TableOrderAnswered;
import com.amansi.cartordering.application.TableOrderCancelledByCustomer;
import com.amansi.cartordering.application.TableOrderPlaced;
import com.amansi.cartordering.application.TableOrderUnanswered;
import com.amansi.cartordering.application.TableWaiterCalled;
import com.amansi.cartordering.application.TableWaiterComing;
import com.amansi.cartordering.domain.TableOrderStatus;
import com.amansi.notifications.domain.Notification;
import com.amansi.notifications.domain.NotificationType;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.util.HashMap;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@Component
class TableNotificationRecorder {

    private static final String WAITER_RING_SECONDS = "60";

    private final NotificationPublisher notifications;
    private final OrderRingService rings;
    private final Clock clock;

    TableNotificationRecorder(NotificationPublisher notifications, OrderRingService rings, Clock clock) {
        this.notifications = notifications;
        this.rings = rings;
        this.clock = clock;
    }

    @ApplicationModuleListener
    void on(TableOrderPlaced event) {
        rings.announce(event.businessId(), event.orderId(), NotificationType.NEW_TABLE_ORDER,
            restaurantParams(event.visitId(), event.reference(), event.tableNumber()));
    }

    @ApplicationModuleListener
    void on(TableOrderCancelledByCustomer event) {
        record(event.businessId(), NotificationType.TABLE_ORDER_CANCELLED_BY_CUSTOMER,
            restaurantParams(event.visitId(), event.reference(), event.tableNumber()));
    }

    @ApplicationModuleListener
    void on(TableOrderUnanswered event) {
        record(event.businessId(), NotificationType.TABLE_ORDER_UNANSWERED,
            restaurantParams(event.visitId(), event.reference(), event.tableNumber()));
        record(event.customerId(), NotificationType.TABLE_ORDER_NO_ANSWER,
            customerParams(event.visitId(), event.reference(), event.businessName()));
    }

    @ApplicationModuleListener
    void on(TableOrderAnswered event) {
        typeOf(event.status()).ifPresent(type -> {
            var params = new HashMap<>(customerParams(event.visitId(), event.reference(), event.businessName()));
            if (event.reason() != null) {
                params.put("reason", event.reason());
            }
            record(event.customerId(), type, params);
        });
    }

    @ApplicationModuleListener
    void on(TableCashAsked event) {
        record(event.businessId(), NotificationType.TABLE_CASH_ASKED, tableParams(event.visitId(), event.tableNumber()));
    }

    @ApplicationModuleListener
    void on(TableBillPaid event) {
        record(event.businessId(), NotificationType.TABLE_BILL_PAID, tableParams(event.visitId(), event.tableNumber()));
    }

    @ApplicationModuleListener
    void on(TableJoinAsked event) {
        var params = tableParams(event.visitId(), event.tableNumber());
        record(event.businessId(), NotificationType.TABLE_JOIN_ASKED, params);
        event.peopleAtTheTable().forEach(person -> record(person, NotificationType.TABLE_JOIN_ASKED, params));
    }

    @ApplicationModuleListener
    void on(TableJoinAnswered event) {
        if (event.welcome()) {
            record(event.customerId(), NotificationType.TABLE_JOIN_ACCEPTED, Map.of(
                "visitId", event.visitId().toString(), "businessName", event.businessName(),
                "tableNumber", Integer.toString(event.tableNumber())));
        } else {
            record(event.customerId(), NotificationType.TABLE_JOIN_REFUSED, Map.of("businessName", event.businessName()));
        }
    }

    @ApplicationModuleListener
    void on(TableWaiterCalled event) {
        var params = new HashMap<>(tableParams(event.visitId(), event.tableNumber()));
        params.put("reason", event.reason().name());
        params.put(PushMessageCatalog.RING_SECONDS, WAITER_RING_SECONDS);
        record(event.businessId(), NotificationType.TABLE_WAITER_CALLED, params);
    }

    @ApplicationModuleListener
    void on(TableWaiterComing event) {
        record(event.customerId(), NotificationType.TABLE_WAITER_COMING, Map.of(
            "visitId", event.visitId().toString(), "businessName", event.businessName()));
    }

    private static Map<String, String> tableParams(UUID visitId, int tableNumber) {
        return Map.of("visitId", visitId.toString(), "tableNumber", Integer.toString(tableNumber));
    }

    private static Optional<NotificationType> typeOf(TableOrderStatus status) {
        return switch (status) {
            case ACCEPTED -> Optional.of(NotificationType.TABLE_ORDER_ACCEPTED);
            case SERVED -> Optional.of(NotificationType.TABLE_ORDER_SERVED);
            case REJECTED, CANCELLED -> Optional.of(NotificationType.TABLE_ORDER_REFUSED);
            case PENDING_PAYMENT, PLACED, PREPARING -> Optional.empty();
        };
    }

    private static Map<String, String> restaurantParams(UUID visitId, String reference, int tableNumber) {
        return Map.of(
            "visitId", visitId.toString(), "orderReference", reference, "tableNumber", Integer.toString(tableNumber));
    }

    private static Map<String, String> customerParams(UUID visitId, String reference, String businessName) {
        return Map.of("visitId", visitId.toString(), "orderReference", reference, "businessName", businessName);
    }

    private void record(UUID recipientId, NotificationType type, Map<String, String> params) {
        notifications.publish(Notification.create(recipientId, type, params, clock.instant()));
    }
}
