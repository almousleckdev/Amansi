package com.amansi.booking.domain;

import org.springframework.modulith.NamedInterface;

import java.time.Duration;
import java.time.Instant;
import java.time.LocalTime;
import java.time.ZoneId;
import java.util.Optional;

@NamedInterface
public enum BookingReminder {
    DAY_BEFORE(true, Duration.ZERO, Duration.ZERO, Duration.ofHours(24)),
    TABLE_SOON(true, Duration.ofHours(2), Duration.ofMinutes(30), Duration.ofMinutes(30)),
    TIME_TO_LEAVE(true, Duration.ofMinutes(30), Duration.ZERO, Duration.ZERO),
    TABLE_READY(true, Duration.ZERO, Duration.ofMinutes(-30), Duration.ofMinutes(-30)),
    CARD_OVER(true, Duration.ofMinutes(-30), Duration.ofHours(-3), Duration.ofHours(-3)),
    RESTAURANT_ONE_HOUR(false, Duration.ofHours(1), Duration.ZERO, Duration.ofHours(1)),
    RESTAURANT_ATTENDANCE(false, Duration.ofMinutes(-15), Duration.ofHours(-3), Duration.ofMinutes(-15));

    private static final LocalTime EVENING = LocalTime.of(18, 0);
    private static final LocalTime TOO_LATE_IN_THE_EVENING = LocalTime.of(21, 0);

    private final boolean forCustomer;
    private final Duration dueBefore;
    private final Duration uselessBefore;
    private final Duration acceptedAhead;

    BookingReminder(boolean forCustomer, Duration dueBefore, Duration uselessBefore, Duration acceptedAhead) {
        this.forCustomer = forCustomer;
        this.dueBefore = dueBefore;
        this.uselessBefore = uselessBefore;
        this.acceptedAhead = acceptedAhead;
    }

    public boolean isForCustomer() {
        return forCustomer;
    }

    public Optional<ReminderWindow> windowAt(Instant now, ZoneId zone) {
        return this == DAY_BEFORE
            ? tomorrow(now, zone)
            : Optional.of(new ReminderWindow(now.plus(uselessBefore), now.plus(dueBefore), acceptedAhead));
    }

    private Optional<ReminderWindow> tomorrow(Instant now, ZoneId zone) {
        var local = now.atZone(zone);
        var time = local.toLocalTime();
        if (time.isBefore(EVENING) || !time.isBefore(TOO_LATE_IN_THE_EVENING)) {
            return Optional.empty();
        }
        var tomorrow = local.toLocalDate().plusDays(1);
        return Optional.of(new ReminderWindow(
            tomorrow.atStartOfDay(zone).toInstant().minusNanos(1_000),
            tomorrow.plusDays(1).atStartOfDay(zone).toInstant().minusNanos(1_000), acceptedAhead));
    }
}
