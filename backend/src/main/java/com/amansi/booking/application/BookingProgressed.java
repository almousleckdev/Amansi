package com.amansi.booking.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record BookingProgressed(UUID bookingId) {
}
