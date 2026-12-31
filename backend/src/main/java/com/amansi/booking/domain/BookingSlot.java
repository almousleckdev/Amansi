package com.amansi.booking.domain;

import java.time.Duration;
import java.time.Instant;
import java.time.ZoneId;
import java.time.temporal.ChronoUnit;

public record BookingSlot(Instant start) {

    public static final Duration STEP = Duration.ofMinutes(30);

    public static BookingSlot starting(Instant start, ZoneId zone) {
        if (!isSlotStart(start, zone)) {
            throw new IllegalArgumentException("a slot starts on the hour or the half hour");
        }
        return new BookingSlot(start);
    }

    public static BookingSlot containing(Instant moment, ZoneId zone) {
        var hour = moment.atZone(zone).truncatedTo(ChronoUnit.HOURS).toInstant();
        var halfHour = hour.plus(STEP);
        return new BookingSlot(moment.isBefore(halfHour) ? hour : halfHour);
    }

    public static boolean isSlotStart(Instant moment, ZoneId zone) {
        return containing(moment, zone).start().equals(moment);
    }
}
