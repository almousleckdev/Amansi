package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.domain.DeliveryTask;

public record RestaurantPinResponse(String name, double latitude, double longitude) {

    static RestaurantPinResponse from(DeliveryTask task) {
        var pickup = task.pickup();
        return new RestaurantPinResponse(pickup.name(), pickup.point().latitude(), pickup.point().longitude());
    }
}
