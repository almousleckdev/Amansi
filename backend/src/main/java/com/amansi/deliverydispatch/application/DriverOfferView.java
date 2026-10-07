package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DeliveryOffer;
import com.amansi.deliverydispatch.domain.DeliveryTask;

public record DriverOfferView(DeliveryOffer offer, DeliveryTask task, TravelLeg toPickup, TravelLeg delivery) {
}
