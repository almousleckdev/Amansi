package com.amansi.booking.domain;

import java.time.Duration;
import java.time.Instant;
import java.time.ZoneId;

public record BookingPolicy(Duration minLead, Duration maxLead, int maxPartySize, Duration visit) {

    public void requireBookable(Instant now, Instant startsAt, int partySize, ZoneId zone) {
        requirePartySize(partySize);
        requireHalfHour(startsAt, zone);
        if (isTooSoon(now, startsAt)) {
            throw new BookingRuleViolation(
                BookingRuleViolationReason.TOO_SOON, "a booking must be made at least " + minLead.toHours() + " hours ahead");
        }
        requireNotTooFar(now, startsAt);
    }

    public void requireAddable(Instant now, Instant startsAt, ZoneId zone) {
        requireHalfHour(startsAt, zone);
        if (isPassed(now, startsAt, zone)) {
            throw new BookingRuleViolation(BookingRuleViolationReason.PASSED, "the time of this booking has passed");
        }
        requireNotTooFar(now, startsAt);
    }

    public boolean isAddable(Instant now, Instant startsAt, ZoneId zone) {
        return !isPassed(now, startsAt, zone) && !isTooFar(now, startsAt);
    }

    private static boolean isPassed(Instant now, Instant startsAt, ZoneId zone) {
        return startsAt.isBefore(BookingSlot.containing(now, zone).start());
    }

    private static void requireHalfHour(Instant startsAt, ZoneId zone) {
        if (!BookingSlot.isSlotStart(startsAt, zone)) {
            throw new BookingRuleViolation(
                BookingRuleViolationReason.NOT_ON_THE_HALF_HOUR, "a booking starts on the hour or the half hour");
        }
    }

    private void requireNotTooFar(Instant now, Instant startsAt) {
        if (isTooFar(now, startsAt)) {
            throw new BookingRuleViolation(
                BookingRuleViolationReason.TOO_FAR, "a booking can be made at most " + maxLead.toDays() + " days ahead");
        }
    }

    public void requirePartySize(int partySize) {
        if (partySize < 1 || partySize > maxPartySize) {
            throw new BookingRuleViolation(
                BookingRuleViolationReason.PARTY_SIZE, "a booking is for 1 to " + maxPartySize + " guests");
        }
    }

    public boolean isWithinWindow(Instant now, Instant startsAt) {
        return !isTooSoon(now, startsAt) && !isTooFar(now, startsAt);
    }

    private boolean isTooSoon(Instant now, Instant startsAt) {
        return startsAt.isBefore(now.plus(minLead));
    }

    private boolean isTooFar(Instant now, Instant startsAt) {
        return startsAt.isAfter(now.plus(maxLead));
    }
}
