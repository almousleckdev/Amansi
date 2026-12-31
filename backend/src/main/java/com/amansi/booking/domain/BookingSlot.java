package com.amansi.booking.domain;

import java.time.Instant;
import java.time.ZoneId;
import java.time.temporal.ChronoUnit;

public record BookingSlot(Instant start) {

    public static BookingSlot starting(Instant start, ZoneId zone) {
        if (!isSlotStart(start, zone)) {
            throw new IllegalArgumentException("a slot starts on the hour");
        }
        return new BookingSlot(start);
    }

    public static BookingSlot containing(Instant moment, ZoneId zone) {
        return new BookingSlot(moment.atZone(zone).truncatedTo(ChronoUnit.HOURS).toInstant());
    }

    public static boolean isSlotStart(Instant moment, ZoneId zone) {
        return moment.atZone(zone).truncatedTo(ChronoUnit.HOURS).toInstant().equals(moment);
    }
}
