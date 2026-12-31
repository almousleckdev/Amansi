package com.amansi.booking.domain;

import org.junit.jupiter.api.Test;

import java.time.Duration;
import java.time.Instant;
import java.time.ZoneId;

import static org.assertj.core.api.Assertions.assertThat;

class BookingReminderTests {

    private static final ZoneId BAMAKO = ZoneId.of("Africa/Bamako");
    private static final Instant START = Instant.parse("2026-12-31T20:00:00Z");

    @Test
    void theDayBeforeIsOnlyAnnouncedInTheEvening() {
        assertThat(BookingReminder.DAY_BEFORE.windowAt(Instant.parse("2026-12-30T17:59:59Z"), BAMAKO)).isEmpty();
        assertThat(BookingReminder.DAY_BEFORE.windowAt(Instant.parse("2026-12-30T21:00:00Z"), BAMAKO)).isEmpty();

        var window = BookingReminder.DAY_BEFORE.windowAt(Instant.parse("2026-12-30T18:00:00Z"), BAMAKO).orElseThrow();
        assertThat(covers(window, Instant.parse("2026-12-30T23:59:00Z"))).isFalse();
        assertThat(covers(window, Instant.parse("2026-12-31T00:00:00Z"))).isTrue();
        assertThat(covers(window, Instant.parse("2026-12-31T23:59:00Z"))).isTrue();
        assertThat(covers(window, Instant.parse("2027-01-01T00:00:00Z"))).isFalse();
        assertThat(window.acceptedAhead()).isEqualTo(Duration.ofHours(24));
    }

    @Test
    void theCardStepsFollowEachOtherWithoutOverlapping() {
        assertDue(BookingReminder.TABLE_SOON, -120, -31);
        assertDue(BookingReminder.TIME_TO_LEAVE, -30, -1);
        assertDue(BookingReminder.TABLE_READY, 0, 29);
        assertDue(BookingReminder.CARD_OVER, 30, 179);
    }

    @Test
    void theRestaurantIsRemindedBeforeAndAskedAfter() {
        assertDue(BookingReminder.RESTAURANT_ONE_HOUR, -60, -1);
        assertDue(BookingReminder.RESTAURANT_ATTENDANCE, 15, 179);
        assertThat(BookingReminder.RESTAURANT_ONE_HOUR.isForCustomer()).isFalse();
    }

    @Test
    void thePhaseOfTheCardFollowsTheClock() {
        assertThat(phaseAt(-121)).isEqualTo(BookingProgressPhase.CLOSED);
        assertThat(phaseAt(-120)).isEqualTo(BookingProgressPhase.TABLE_SOON);
        assertThat(phaseAt(-30)).isEqualTo(BookingProgressPhase.TIME_TO_LEAVE);
        assertThat(phaseAt(0)).isEqualTo(BookingProgressPhase.TABLE_READY);
        assertThat(phaseAt(30)).isEqualTo(BookingProgressPhase.CLOSED);
    }

    private static BookingProgressPhase phaseAt(int minutes) {
        return BookingProgressPhase.at(minutesFromStart(minutes), START);
    }

    private static void assertDue(BookingReminder reminder, int firstMinute, int lastMinute) {
        assertThat(isDue(reminder, firstMinute - 1)).isFalse();
        assertThat(isDue(reminder, firstMinute)).isTrue();
        assertThat(isDue(reminder, lastMinute)).isTrue();
        assertThat(isDue(reminder, lastMinute + 1)).isFalse();
    }

    private static boolean isDue(BookingReminder reminder, int minutes) {
        return covers(reminder.windowAt(minutesFromStart(minutes), BAMAKO).orElseThrow(), START);
    }

    private static boolean covers(ReminderWindow window, Instant startsAt) {
        return startsAt.isAfter(window.startsAfter()) && !startsAt.isAfter(window.startsUpTo());
    }

    private static Instant minutesFromStart(int minutes) {
        return START.plus(Duration.ofMinutes(minutes));
    }
}
