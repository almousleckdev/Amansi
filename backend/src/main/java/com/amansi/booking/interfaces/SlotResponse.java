package com.amansi.booking.interfaces;

import com.amansi.booking.application.SlotAvailability;

import java.time.Instant;

public record SlotResponse(Instant startsAt, boolean available, int remainingSeats) {

    static SlotResponse from(SlotAvailability slot) {
        return new SlotResponse(slot.startsAt(), slot.available(), slot.remainingSeats());
    }
}
