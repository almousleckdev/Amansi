package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.application.DriverDeliveryView;
import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;

public record DeliveryResponse(
    UUID id,
    UUID orderId,
    String orderReference,
    String status,
    int itemCount,
    PickupResponse pickup,
    DropoffResponse dropoff,
    Money deliveryFee,
    Money driverEarning,
    @Nullable LegResponse remaining,
    LegResponse delivery,
    Map<String, Instant> reachedAt,
    List<RoutePointResponse> route,
    @Nullable String restaurantLogoUrl,
    @Nullable String customerPhotoUrl) {

    static DeliveryResponse from(DriverDeliveryView view, ContactNumbers numbers) {
        var task = view.task();
        return new DeliveryResponse(
            task.id(), task.orderId(), task.orderReference(), task.status().name(), task.itemCount(), PickupResponse.from(task),
            DropoffResponse.from(task, numbers.shown(task.dropoff().recipientPhone())), task.deliveryFee(),
            task.driverEarning(), LegResponse.from(view.remaining()),
            LegResponse.from(view.delivery()), DeliveryTimeline.of(task), RoadRouteMapper.pointsOf(view.route()),
            view.pictures().restaurantLogoUrl(), view.pictures().customerPhotoUrl());
    }
}
