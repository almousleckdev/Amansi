package com.amansi.notifications.application;

import com.amansi.deliverydispatch.application.DeliveryCodeLocked;
import com.amansi.deliverydispatch.application.DispatchFailed;
import com.amansi.driveridentity.application.DriverCard;
import com.amansi.driveridentity.application.DriverCardQueryService;
import com.amansi.identityinfrastructure.application.OtpDailySendCeilingReached;
import com.amansi.notifications.domain.Notification;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.platformadmin.application.ActiveAdminQuery;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.util.HashMap;
import java.util.Map;

@Component
class AdminNotificationRecorder {

    private final NotificationPublisher notifications;
    private final ActiveAdminQuery admins;
    private final DriverCardQueryService drivers;
    private final Clock clock;

    AdminNotificationRecorder(
            NotificationPublisher notifications, ActiveAdminQuery admins, DriverCardQueryService drivers, Clock clock) {
        this.notifications = notifications;
        this.admins = admins;
        this.drivers = drivers;
        this.clock = clock;
    }

    @ApplicationModuleListener
    void on(DeliveryCodeLocked event) {
        var params = new HashMap<String, String>();
        params.put("deliveryId", event.deliveryId().toString());
        params.put("orderId", event.orderId().toString());
        params.put("orderReference", event.orderReference());
        params.put("businessId", event.businessId().toString());
        params.put("vendorName", event.vendorName());
        params.put("vendorAddress", event.vendorAddress());
        put(params, "vendorPhone", event.vendorPhone());
        params.put("customerId", event.customerId().toString());
        put(params, "customerName", event.recipientName());
        put(params, "customerPhone", event.recipientPhone());
        params.put("dropoffAddress", event.dropoffAddress());
        params.put("driverId", event.driverId().toString());
        drivers.find(event.driverId()).ifPresent(driver -> putDriver(params, driver));
        params.put("failedAttempts", Integer.toString(event.failedAttempts()));
        params.put("lockedAt", event.lockedAt().toString());
        var now = clock.instant();
        admins.activeAdminIds().forEach(adminId -> notifications.publish(
            Notification.create(adminId, NotificationType.DELIVERY_CODE_LOCKED, Map.copyOf(params), now)));
    }

    @ApplicationModuleListener
    void on(DispatchFailed event) {
        var params = Map.of(
            "deliveryId", event.deliveryId().toString(), "orderId", event.orderId().toString(),
            "orderReference", event.orderReference(), "businessId", event.businessId().toString(),
            "vendorName", event.vendorName());
        var now = clock.instant();
        admins.activeAdminIds().forEach(adminId -> notifications.publish(
            Notification.create(adminId, NotificationType.DISPATCH_FAILED, params, now)));
    }

    @ApplicationModuleListener
    void on(OtpDailySendCeilingReached event) {
        var params = Map.of(
            "date", event.date(), "sendCount", Long.toString(event.sendCount()), "ceiling", Integer.toString(event.ceiling()));
        var now = clock.instant();
        admins.activeAdminIds().forEach(adminId -> notifications.publish(
            Notification.create(adminId, NotificationType.OTP_DAILY_CEILING_REACHED, params, now)));
    }

    private static void putDriver(Map<String, String> params, DriverCard driver) {
        params.put("driverName", driver.fullName());
        params.put("driverPhone", driver.phoneNumber());
        put(params, "driverPlate", driver.plateNumber());
    }

    private static void put(Map<String, String> params, String key, String value) {
        if (value != null && !value.isBlank()) {
            params.put(key, value);
        }
    }
}
