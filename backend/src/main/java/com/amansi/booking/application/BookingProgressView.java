package com.amansi.booking.application;

import com.amansi.booking.domain.BookingProgressPhase;
import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.UUID;

@NamedInterface
public record BookingProgressView(
    UUID customerId, String businessName, Instant startsAt, int partySize, BookingProgressPhase phase) {

    public Instant shownUntil() {
        return startsAt.plus(BookingProgressPhase.SHOWN_AFTER);
    }
}
