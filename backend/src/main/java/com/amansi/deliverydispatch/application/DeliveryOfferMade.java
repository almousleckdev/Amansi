package com.amansi.deliverydispatch.application;

import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.UUID;

@NamedInterface
public record DeliveryOfferMade(UUID offerId, UUID driverId, String pickupName, long pickupDistanceMeters, Instant expiresAt) {
}
