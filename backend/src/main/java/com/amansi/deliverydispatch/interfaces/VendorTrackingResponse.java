package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.application.VendorTrackingView;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record VendorTrackingResponse(
    UUID deliveryId,
    String status,
    @Nullable String driverFirstName,
    RestaurantPinResponse restaurant,
    @Nullable PositionResponse riderPosition) {

    static VendorTrackingResponse from(VendorTrackingView view) {
        var task = view.task();
        return new VendorTrackingResponse(
            task.id(), task.status().name(), view.driverFirstName(), RestaurantPinResponse.from(task),
            PositionResponse.from(view.riderPosition()));
    }
}
