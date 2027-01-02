package com.amansi.booking.application;

import com.amansi.booking.domain.Attendance;
import com.amansi.booking.domain.Booking;
import org.springframework.modulith.NamedInterface;

import java.time.Duration;
import java.time.Instant;
import java.util.Objects;
import java.util.UUID;

@NamedInterface
public record BookingAttendanceRecorded(
    UUID bookingId, UUID customerId, UUID businessId, UUID locationId, String businessName, Instant arrivedFrom,
    Instant endsAt, boolean arrived) {

    private static final Duration ARRIVAL_BEFORE_START = Duration.ofHours(1);

    static BookingAttendanceRecorded of(Booking booking) {
        var outcome = booking.outcome();
        var arrived = outcome != null && outcome.attendance() == Attendance.ARRIVED;
        var leftAt = outcome == null ? null : outcome.leftAt();
        return new BookingAttendanceRecorded(
            booking.id(), Objects.requireNonNull(booking.customerId()), booking.businessId(), booking.locationId(),
            booking.businessDisplayName(), booking.startsAt().minus(ARRIVAL_BEFORE_START),
            leftAt == null ? booking.endsAt() : leftAt, arrived);
    }
}
