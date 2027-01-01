package com.amansi.booking.domain;

import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

@NamedInterface
public record BookingContact(
    UUID bookingId, UUID customerId, UUID businessId, Instant startsAt, int partySize, boolean accepted,
    List<UUID> tableIds, boolean open) {
}
