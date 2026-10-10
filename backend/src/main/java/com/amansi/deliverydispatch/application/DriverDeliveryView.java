package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DeliveryPartyPictures;
import com.amansi.deliverydispatch.domain.DeliveryTask;
import com.amansi.deliverydispatch.domain.RoadRoute;
import org.jspecify.annotations.Nullable;

public record DriverDeliveryView(
    DeliveryTask task, @Nullable TravelLeg remaining, TravelLeg delivery, @Nullable RoadRoute route,
    DeliveryPartyPictures pictures) {
}
