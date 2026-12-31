package com.amansi.booking.domain;

import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.time.ZoneId;

import static org.assertj.core.api.Assertions.assertThat;

class BookingSlotTests {

    private static final ZoneId BAMAKO = ZoneId.of("Africa/Bamako");

    @Test
    void aSlotStartsOnTheHourOrTheHalfHour() {
        var slot = BookingSlot.starting(Instant.parse("2026-10-10T19:00:00Z"), BAMAKO);

        assertThat(slot.start()).isEqualTo(Instant.parse("2026-10-10T19:00:00Z"));
        assertThat(BookingSlot.starting(Instant.parse("2026-10-10T19:30:00Z"), BAMAKO).start())
            .isEqualTo(Instant.parse("2026-10-10T19:30:00Z"));
    }

    @Test
    void aMomentBelongsToTheSlotOfItsHalfHour() {
        assertThat(BookingSlot.containing(Instant.parse("2026-10-10T19:29:59Z"), BAMAKO).start())
            .isEqualTo(Instant.parse("2026-10-10T19:00:00Z"));
        assertThat(BookingSlot.containing(Instant.parse("2026-10-10T19:45:30Z"), BAMAKO).start())
            .isEqualTo(Instant.parse("2026-10-10T19:30:00Z"));
    }

    @Test
    void onlyAMomentOnTheHalfHourIsASlotStart() {
        assertThat(BookingSlot.isSlotStart(Instant.parse("2026-10-10T19:00:00Z"), BAMAKO)).isTrue();
        assertThat(BookingSlot.isSlotStart(Instant.parse("2026-10-10T19:30:00Z"), BAMAKO)).isTrue();
        assertThat(BookingSlot.isSlotStart(Instant.parse("2026-10-10T19:15:00Z"), BAMAKO)).isFalse();
        assertThat(BookingSlot.isSlotStart(Instant.parse("2026-10-10T19:00:01Z"), BAMAKO)).isFalse();
    }

    @Test
    void aMomentOffTheHalfHourIsRejectedAsAStart() {
        org.assertj.core.api.Assertions.assertThatThrownBy(
                () -> BookingSlot.starting(Instant.parse("2026-10-10T19:15:00Z"), BAMAKO))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void sameStartMeansSameSlot() {
        assertThat(BookingSlot.starting(Instant.parse("2026-10-10T19:00:00Z"), BAMAKO))
            .isEqualTo(BookingSlot.containing(Instant.parse("2026-10-10T19:29:59Z"), BAMAKO));
    }
}
