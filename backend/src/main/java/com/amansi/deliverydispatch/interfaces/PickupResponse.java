package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.domain.DeliveryTask;
import org.jspecify.annotations.Nullable;

public record PickupResponse(
    String name, String address, @Nullable String phoneNumber, double latitude, double longitude) {

    static PickupResponse from(DeliveryTask task) {
        var pickup = task.pickup();
        return new PickupResponse(
            pickup.name(), pickup.address(), pickup.phoneNumber(), pickup.point().latitude(),
            pickup.point().longitude());
    }
}
