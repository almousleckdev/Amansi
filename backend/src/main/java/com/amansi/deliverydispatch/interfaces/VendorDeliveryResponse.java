package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.application.VendorDeliveryView;
import com.amansi.deliverydispatch.domain.DeliveryStatus;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record VendorDeliveryResponse(
    UUID deliveryId,
    UUID orderId,
    String orderReference,
    String status,
    @Nullable String driverFirstName,
    String dropoffLandmark,
    @Nullable String dropoffNeighborhood,
    int itemCount,
    long distanceMeters,
    Instant createdAt,
    @Nullable Instant assignedAt,
    @Nullable Instant pickedUpAt,
    @Nullable Instant deliveredAt) {

    static VendorDeliveryResponse from(VendorDeliveryView view) {
        var task = view.task();
        return new VendorDeliveryResponse(
            task.id(), task.orderId(), task.orderReference(), task.status().name(), view.driverFirstName(),
            task.dropoff().landmark(), task.dropoff().neighborhood(), task.itemCount(), task.deliveryDistanceMeters(),
            task.createdAt(), task.reachedAt(DeliveryStatus.ASSIGNED), task.reachedAt(DeliveryStatus.PICKED_UP),
            task.reachedAt(DeliveryStatus.DELIVERED));
    }
}
