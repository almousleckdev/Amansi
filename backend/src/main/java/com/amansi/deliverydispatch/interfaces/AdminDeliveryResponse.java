package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.domain.DeliveryTask;
import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.Map;
import java.util.UUID;

public record AdminDeliveryResponse(
    UUID id,
    UUID orderId,
    UUID businessId,
    UUID customerId,
    String orderReference,
    String status,
    @Nullable UUID driverId,
    int offersMade,
    int deliveryCodeFailures,
    boolean codeLocked,
    PickupResponse pickup,
    AdminDropoffResponse dropoff,
    Money deliveryFee,
    Money driverEarning,
    Instant createdAt,
    Map<String, Instant> reachedAt) {

    static AdminDeliveryResponse from(DeliveryTask task, int maxCodeFailures) {
        return new AdminDeliveryResponse(
            task.id(), task.orderId(), task.businessId(), task.customerId(), task.orderReference(),
            task.status().name(), task.driverId(), task.offersMade(), task.deliveryCodeFailures(),
            task.isCodeLocked(maxCodeFailures), PickupResponse.from(task), AdminDropoffResponse.from(task.dropoff()),
            task.deliveryFee(), task.driverEarning(), task.createdAt(), DeliveryTimeline.of(task));
    }
}
