package com.amansi.booking.application;

import java.time.Instant;

public record SlotAvailability(Instant startsAt, boolean withinReach, boolean available, int remainingSeats) {
}
