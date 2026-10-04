package com.amansi.booking.domain;

import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.time.ZoneId;

import static org.assertj.core.api.Assertions.assertThat;

class BookingSlotTests {

    private static final ZoneId BAMAKO = ZoneId.of("Africa/Bamako");

    @Test
    void aSlotStartsOnTheHourAndLastsOneHour() {
        var slot = BookingSlot.starting(Instant.parse("2026-10-10T19:00:00Z"), BAMAKO);

        assertThat(slot.start()).isEqualTo(Instant.parse("2026-10-10T19:00:00Z"));
        assertThat(slot.end()).isEqualTo(Instant.parse("2026-10-10T20:00:00Z"));
    }

    @Test
    void aMomentBelongsToTheSlotOfItsHour() {
        var slot = BookingSlot.containing(Instant.parse("2026-10-10T19:45:30Z"), BAMAKO);

        assertThat(slot.start()).isEqualTo(Instant.parse("2026-10-10T19:00:00Z"));
    }

    @Test
    void onlyAMomentOnTheHourIsASlotStart() {
        assertThat(BookingSlot.isSlotStart(Instant.parse("2026-10-10T19:00:00Z"), BAMAKO)).isTrue();
        assertThat(BookingSlot.isSlotStart(Instant.parse("2026-10-10T19:30:00Z"), BAMAKO)).isFalse();
        assertThat(BookingSlot.isSlotStart(Instant.parse("2026-10-10T19:00:01Z"), BAMAKO)).isFalse();
    }

    @Test
    void aMomentOffTheHourIsRejectedAsAStart() {
        org.assertj.core.api.Assertions.assertThatThrownBy(
                () -> BookingSlot.starting(Instant.parse("2026-10-10T19:30:00Z"), BAMAKO))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void sameStartMeansSameSlot() {
        assertThat(BookingSlot.starting(Instant.parse("2026-10-10T19:00:00Z"), BAMAKO))
            .isEqualTo(BookingSlot.containing(Instant.parse("2026-10-10T19:59:59Z"), BAMAKO));
    }
}
