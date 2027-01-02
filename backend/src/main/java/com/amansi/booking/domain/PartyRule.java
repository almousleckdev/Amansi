package com.amansi.booking.domain;

import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;

public final class PartyRule {

    public static final int LARGEST = 200;
    public static final int SOONEST_DAYS = 2;
    public static final int FARTHEST_DAYS = 180;
    public static final int MOST_OPEN = 3;
    public static final Duration STAYS_OPEN = Duration.ofDays(3);
    public static final Duration REMINDED_AFTER = Duration.ofDays(1);

    private PartyRule() {
    }

    public static void requireAskable(Instant startsAt, int partySize, int largestBooking, Instant now, ZoneId zone) {
        if (partySize <= largestBooking || partySize > LARGEST) {
            throw new BookingRuleViolation(
                BookingRuleViolationReason.PARTY_SIZE, "a party is for " + (largestBooking + 1) + " to " + LARGEST + " guests");
        }
        requireHalfHour(startsAt, zone);
        var today = LocalDate.ofInstant(now, zone);
        var day = LocalDate.ofInstant(startsAt, zone);
        if (day.isBefore(today.plusDays(SOONEST_DAYS))) {
            throw new BookingRuleViolation(
                BookingRuleViolationReason.TOO_SOON, "a party is asked for at least " + SOONEST_DAYS + " days ahead");
        }
        if (day.isAfter(today.plusDays(FARTHEST_DAYS))) {
            throw new BookingRuleViolation(
                BookingRuleViolationReason.TOO_FAR, "a party is asked for at most " + FARTHEST_DAYS + " days ahead");
        }
    }

    public static void requireHalfHour(Instant startsAt, ZoneId zone) {
        if (!BookingSlot.isSlotStart(startsAt, zone)) {
            throw new BookingRuleViolation(
                BookingRuleViolationReason.NOT_ON_THE_HALF_HOUR, "a party starts on the hour or the half hour");
        }
    }

    public static Instant closesAt(Instant now, Instant startsAt, ZoneId zone) {
        var dayOfTheParty = LocalDate.ofInstant(startsAt, zone).atStartOfDay(zone).toInstant();
        var latest = now.plus(STAYS_OPEN);
        return latest.isBefore(dayOfTheParty) ? latest : dayOfTheParty;
    }
}
