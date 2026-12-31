package com.amansi.booking.application;

import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.UUID;

@NamedInterface
public record BookingUnanswered(UUID customerId, String businessName, String locationName, Instant startsAt) {
}
