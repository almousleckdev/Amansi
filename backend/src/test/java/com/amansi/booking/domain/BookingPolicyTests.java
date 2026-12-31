package com.amansi.booking.domain;

import org.junit.jupiter.api.Test;

import java.time.Duration;
import java.time.Instant;
import java.time.ZoneId;

import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class BookingPolicyTests {

    private static final ZoneId BAMAKO = ZoneId.of("Africa/Bamako");
    private static final Instant NOW = Instant.parse("2026-10-04T10:00:00Z");
    private static final BookingPolicy POLICY = new BookingPolicy(Duration.ofHours(2), Duration.ofDays(60), 20, Duration.ofHours(2));

    private static void check(Instant startsAt, int partySize) {
        POLICY.requireBookable(NOW, startsAt, partySize, BAMAKO);
    }

    @Test
    void aSlotOnTheHourWithinTheWindowIsBookable() {
        assertThatCode(() -> check(Instant.parse("2026-10-10T19:00:00Z"), 4)).doesNotThrowAnyException();
    }

    @Test
    void theEarliestAndLatestAllowedSlotsAreBookable() {
        assertThatCode(() -> check(Instant.parse("2026-10-04T12:00:00Z"), 2)).doesNotThrowAnyException();
        assertThatCode(() -> check(Instant.parse("2026-12-03T10:00:00Z"), 2)).doesNotThrowAnyException();
    }

    @Test
    void aSlotLessThanTheLeadTimeAwayIsRefused() {
        assertThatThrownBy(() -> check(Instant.parse("2026-10-04T11:00:00Z"), 2))
            .isInstanceOf(BookingRuleViolation.class)
            .hasMessageContaining("2 hours")
            .extracting(error -> ((BookingRuleViolation) error).reason()).isEqualTo(BookingRuleViolationReason.TOO_SOON);
    }

    @Test
    void aSlotBeyondTheFarthestDayIsRefused() {
        assertThatThrownBy(() -> check(Instant.parse("2026-12-04T10:00:00Z"), 2))
            .isInstanceOf(BookingRuleViolation.class)
            .hasMessageContaining("60 days")
            .extracting(error -> ((BookingRuleViolation) error).reason()).isEqualTo(BookingRuleViolationReason.TOO_FAR);
    }

    @Test
    void aTimeOffTheHalfHourIsRefused() {
        assertThatThrownBy(() -> check(Instant.parse("2026-10-10T19:15:00Z"), 2))
            .isInstanceOf(BookingRuleViolation.class)
            .hasMessageContaining("half hour")
            .extracting(error -> ((BookingRuleViolation) error).reason()).isEqualTo(BookingRuleViolationReason.NOT_ON_THE_HALF_HOUR);
    }

    @Test
    void thePartyMustHaveBetweenOneAndTheMaximumGuests() {
        assertThatThrownBy(() -> check(Instant.parse("2026-10-10T19:00:00Z"), 0)).isInstanceOf(BookingRuleViolation.class);
        assertThatThrownBy(() -> check(Instant.parse("2026-10-10T19:00:00Z"), 21))
            .isInstanceOf(BookingRuleViolation.class)
            .hasMessageContaining("20");
        assertThatCode(() -> check(Instant.parse("2026-10-10T19:00:00Z"), 20)).doesNotThrowAnyException();
        assertThatCode(() -> check(Instant.parse("2026-10-10T19:00:00Z"), 1)).doesNotThrowAnyException();
    }
}
