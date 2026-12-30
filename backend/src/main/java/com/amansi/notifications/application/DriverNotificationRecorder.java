package com.amansi.notifications.application;

import com.amansi.deliverydispatch.application.DeliveryAssignedByAdmin;
import com.amansi.deliverydispatch.application.DeliveryCancelled;
import com.amansi.deliverydispatch.application.DeliveryCodeUnlocked;
import com.amansi.deliverydispatch.application.DeliveryCompleted;
import com.amansi.deliverydispatch.application.DeliveryOfferMade;
import com.amansi.deliverydispatch.application.DriverSessionLapsed;
import com.amansi.driveridentity.application.DriverApplicationApproved;
import com.amansi.driveridentity.application.DriverApplicationRejected;
import com.amansi.driveridentity.application.DriverDeactivated;
import com.amansi.driveridentity.application.DriverReactivated;
import com.amansi.driveridentity.application.DriverSupportRequestResolved;
import com.amansi.driveridentity.application.DriverSuspended;
import com.amansi.notifications.domain.Notification;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.paymentscommission.application.TipReceived;
import com.amansi.paymentscommission.application.WithdrawalResolved;
import com.amansi.paymentscommission.application.WithdrawalOutcome;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.time.Duration;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

@Component
class DriverNotificationRecorder {

    private final NotificationPublisher notifications;
    private final Clock clock;

    DriverNotificationRecorder(NotificationPublisher notifications, Clock clock) {
        this.notifications = notifications;
        this.clock = clock;
    }

    @ApplicationModuleListener
    void on(DeliveryOfferMade event) {
        record(event.driverId(), NotificationType.NEW_DELIVERY_OFFER, Map.of(
            "pickupName", event.pickupName(),
            "distanceMeters", Long.toString(event.pickupDistanceMeters()),
            PushMessageCatalog.RING_SECONDS, Long.toString(secondsLeft(event))));
    }

    @ApplicationModuleListener
    void on(DriverSessionLapsed event) {
        record(event.driverId(), NotificationType.DRIVER_SET_OFFLINE, Map.of());
    }

    @ApplicationModuleListener
    void on(DriverApplicationApproved event) {
        record(event.driverId(), NotificationType.DRIVER_APPLICATION_APPROVED, Map.of());
    }

    @ApplicationModuleListener
    void on(DriverApplicationRejected event) {
        record(event.driverId(), NotificationType.DRIVER_APPLICATION_REJECTED, Map.of("reason", event.reason()));
    }

    @ApplicationModuleListener
    void on(DriverSuspended event) {
        record(event.driverId(), NotificationType.DRIVER_SUSPENDED, Map.of("reason", event.reason()));
    }

    @ApplicationModuleListener
    void on(DriverReactivated event) {
        record(event.driverId(), NotificationType.DRIVER_REACTIVATED, Map.of());
    }

    @ApplicationModuleListener
    void on(DriverDeactivated event) {
        record(event.driverId(), NotificationType.DRIVER_DEACTIVATED, Map.of("reason", event.reason()));
    }

    @ApplicationModuleListener
    void on(DriverSupportRequestResolved event) {
        record(event.driverId(), NotificationType.SUPPORT_REQUEST_RESOLVED, Map.of("requestId", event.requestId().toString()));
    }

    @ApplicationModuleListener
    void on(DeliveryCancelled event) {
        record(event.driverId(), NotificationType.DELIVERY_CANCELLED, Map.of("orderReference", event.orderReference()));
    }

    @ApplicationModuleListener
    void on(DeliveryAssignedByAdmin event) {
        record(event.driverId(), NotificationType.DELIVERY_ASSIGNED_BY_ADMIN, Map.of("orderReference", event.orderReference()));
    }

    @ApplicationModuleListener
    void on(DeliveryCodeUnlocked event) {
        record(event.driverId(), NotificationType.DELIVERY_CODE_UNLOCKED, Map.of("orderReference", event.orderReference()));
    }

    @ApplicationModuleListener
    void on(DeliveryCompleted event) {
        record(event.driverId(), NotificationType.EARNING_ADDED, Map.of(
            "orderReference", event.orderReference(),
            "amountMinorUnits", Long.toString(event.earning().amountMinorUnits()),
            "currency", event.earning().currency().name()));
    }

    @ApplicationModuleListener
    void on(TipReceived event) {
        record(event.driverId(), NotificationType.TIP_RECEIVED, Map.of(
            "orderReference", event.orderReference(),
            "amountMinorUnits", Long.toString(event.amount().amountMinorUnits()),
            "currency", event.amount().currency().name()));
    }

    @ApplicationModuleListener
    void on(WithdrawalResolved event) {
        var params = new HashMap<String, String>();
        params.put("amountMinorUnits", Long.toString(event.amount().amountMinorUnits()));
        params.put("currency", event.amount().currency().name());
        if (event.reason() != null) {
            params.put("reason", event.reason());
        }
        record(
            event.driverId(),
            event.outcome() == WithdrawalOutcome.PAID ? NotificationType.WITHDRAWAL_PAID : NotificationType.WITHDRAWAL_REJECTED,
            params);
    }

    private long secondsLeft(DeliveryOfferMade offer) {
        return Math.max(1, Duration.between(clock.instant(), offer.expiresAt()).toSeconds());
    }

    private void record(UUID driverId, NotificationType type, Map<String, String> params) {
        notifications.publish(Notification.create(driverId, type, params, clock.instant()));
    }
}
