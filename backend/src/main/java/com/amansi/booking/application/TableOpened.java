package com.amansi.booking.application;

import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.UUID;

@NamedInterface
public record TableOpened(
    UUID customerId, UUID locationId, String businessName, String locationName, Instant startsAt, int partySize) {
}
