package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.application.CustomerDeliveryView;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;

public record TrackingResponse(
    UUID id,
    String status,
    @Nullable String deliveryCode,
    @Nullable DriverSummaryResponse driver,
    @Nullable PositionResponse driverPosition,
    @Nullable LegResponse remaining,
    @Nullable ArrivalWindowResponse arrival,
    PickupResponse pickup,
    DropoffResponse dropoff,
    Map<String, Instant> reachedAt,
    List<RoutePointResponse> route) {

    static TrackingResponse from(CustomerDeliveryView view, ContactNumbers numbers) {
        var task = view.task();
        return new TrackingResponse(
            task.id(), task.status().name(), view.deliveryCode(), DriverSummaryResponse.from(view.driver(), numbers),
            PositionResponse.from(view.driverPosition()), LegResponse.from(view.remainingLeg()),
            ArrivalWindowResponse.from(view.arrival()), PickupResponse.from(task),
            DropoffResponse.from(task, task.dropoff().recipientPhone()),
            DeliveryTimeline.of(task), RoadRouteMapper.pointsOf(view.route()));
    }
}
