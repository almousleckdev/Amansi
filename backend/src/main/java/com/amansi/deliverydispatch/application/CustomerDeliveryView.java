package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DeliveryTask;
import com.amansi.deliverydispatch.domain.DriverPosition;
import com.amansi.deliverydispatch.domain.RoadRoute;
import com.amansi.driveridentity.application.DriverCard;
import org.jspecify.annotations.Nullable;

public record CustomerDeliveryView(
    DeliveryTask task,
    @Nullable String deliveryCode,
    @Nullable DriverCard driver,
    @Nullable DriverPosition driverPosition,
    @Nullable TravelLeg remainingLeg,
    @Nullable ArrivalWindow arrival,
    @Nullable RoadRoute route) {
}
