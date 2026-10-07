package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.application.DriverOfferView;
import com.amansi.sharedkernel.Money;

import java.time.Instant;
import java.util.UUID;

public record OfferResponse(
    UUID id,
    Instant expiresAt,
    UUID deliveryId,
    String orderReference,
    PickupResponse pickup,
    DropoffResponse dropoff,
    int itemCount,
    Money deliveryFee,
    Money driverEarning,
    LegResponse toPickup,
    LegResponse delivery) {

    static OfferResponse from(DriverOfferView view) {
        var task = view.task();
        return new OfferResponse(
            view.offer().id(), view.offer().expiresAt(), task.id(), task.orderReference(), PickupResponse.from(task),
            DropoffResponse.coarseFrom(task), task.itemCount(), task.deliveryFee(), task.driverEarning(),
            LegResponse.from(view.toPickup()), LegResponse.from(view.delivery()));
    }
}
