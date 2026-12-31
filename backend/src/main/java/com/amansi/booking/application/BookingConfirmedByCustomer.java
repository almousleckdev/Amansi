package com.amansi.booking.application;

import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.UUID;

@NamedInterface
public record BookingConfirmedByCustomer(UUID businessId, String locationName, Instant startsAt, int partySize) {
}
