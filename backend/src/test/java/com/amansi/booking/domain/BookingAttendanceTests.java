package com.amansi.booking.domain;

import com.amansi.platform.api.ConflictException;
import com.amansi.sharedkernel.PhoneNumber;
import org.junit.jupiter.api.Test;

import java.time.Duration;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class BookingAttendanceTests {

    private static final Instant SEVEN = Instant.parse("2026-10-10T19:00:00Z");
    private static final Instant MIDNIGHT = Instant.parse("2026-10-11T00:00:00Z");
    private static final Instant MORNING = Instant.parse("2026-10-10T08:00:00Z");
    private static final UUID STAFF = UUID.randomUUID();

    private static Booking pendingAt(Instant startsAt) {
        return Booking.request(
            UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), "ACI 2000", "Chez Fatou", startsAt, Duration.ofHours(2),
            2, Occasion.DINNER, null, PhoneNumber.of("+22370000001"), List.of(), List.of(), MORNING);
    }

    private static Booking accepted() {
        var booking = pendingAt(SEVEN);
        booking.accept(MORNING);
        return booking;
    }

    private static void arrive(Booking booking, Instant when) {
        booking.markArrived(when, STAFF, ZoneOffset.UTC);
    }

    private static void miss(Booking booking, Instant when) {
        booking.markNoShow(when, STAFF, ZoneOffset.UTC);
    }

    private static void assertRefused(Runnable action, BookingRuleViolationReason reason) {
        assertThatThrownBy(action::run).isInstanceOfSatisfying(
            BookingRuleViolation.class, violation -> assertThat(violation.reason()).isEqualTo(reason));
    }

    @Test
    void aGuestArrivesFromOneHourBefore() {
        var booking = accepted();
        assertRefused(() -> arrive(booking, SEVEN.minus(Duration.ofMinutes(61))), BookingRuleViolationReason.TOO_EARLY);

        arrive(booking, SEVEN.minus(Duration.ofMinutes(60)));

        assertThat(booking.outcome()).isEqualTo(
            new VisitOutcome(Attendance.ARRIVED, SEVEN.minus(Duration.ofMinutes(60)), STAFF, null));
        assertThat(booking.status()).isEqualTo(BookingStatus.ACCEPTED);
    }

    @Test
    void aGuestIsMissingFromFifteenMinutesAfter() {
        var booking = accepted();
        assertRefused(() -> miss(booking, SEVEN.plus(Duration.ofMinutes(14))), BookingRuleViolationReason.TOO_EARLY);

        miss(booking, SEVEN.plus(Duration.ofMinutes(15)));

        assertThat(booking.outcome().attendance()).isEqualTo(Attendance.NO_SHOW);
    }

    @Test
    void aMistakeIsCorrectedUntilTheEndOfTheDay() {
        var booking = accepted();
        miss(booking, SEVEN.plus(Duration.ofMinutes(20)));
        arrive(booking, MIDNIGHT.minusSeconds(1));
        assertThat(booking.outcome().attendance()).isEqualTo(Attendance.ARRIVED);

        booking.clearAttendance(MIDNIGHT.minusSeconds(1), ZoneOffset.UTC);
        assertThat(booking.outcome()).isNull();

        assertRefused(() -> arrive(booking, MIDNIGHT), BookingRuleViolationReason.DAY_OVER);
        assertRefused(() -> miss(booking, MIDNIGHT), BookingRuleViolationReason.DAY_OVER);
        assertRefused(() -> booking.clearAttendance(MIDNIGHT, ZoneOffset.UTC), BookingRuleViolationReason.DAY_OVER);
    }

    @Test
    void aVisitThatEndsAfterMidnightIsCorrectedTheNextDay() {
        var booking = pendingAt(Instant.parse("2026-10-10T23:30:00Z"));
        booking.accept(MORNING);

        arrive(booking, MIDNIGHT.plus(Duration.ofHours(10)));

        assertThat(booking.outcome().attendance()).isEqualTo(Attendance.ARRIVED);
    }

    @Test
    void onlyAGuestWhoArrivedCanLeaveEarly() {
        var booking = accepted();
        assertThatThrownBy(() -> booking.leave(SEVEN)).isInstanceOf(ConflictException.class);
        arrive(booking, SEVEN);

        booking.leave(SEVEN.plus(Duration.ofHours(1)));

        assertThat(booking.outcome().leftAt()).isEqualTo(SEVEN.plus(Duration.ofHours(1)));
        assertThatThrownBy(() -> booking.leave(SEVEN.plus(Duration.ofHours(1)))).isInstanceOf(ConflictException.class);
    }

    @Test
    void attendanceIsOnlyForAcceptedBookings() {
        var pending = pendingAt(SEVEN);

        assertThatThrownBy(() -> arrive(pending, SEVEN)).isInstanceOf(ConflictException.class);
        assertThatThrownBy(() -> miss(pending, SEVEN.plus(Duration.ofHours(1)))).isInstanceOf(ConflictException.class);
    }

    @Test
    void aGuestWhoArrivedEarlyCanNoLongerCancel() {
        var booking = accepted();
        arrive(booking, SEVEN.minus(Duration.ofMinutes(30)));

        assertThatThrownBy(() -> booking.cancelByCustomer(SEVEN.minus(Duration.ofMinutes(20)), "Malade"))
            .isInstanceOf(ConflictException.class);
        assertThatThrownBy(() -> booking.cancelByRestaurant(SEVEN.minus(Duration.ofMinutes(20)), "Panne"))
            .isInstanceOf(ConflictException.class);
    }
}
