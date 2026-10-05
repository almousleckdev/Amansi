package com.amansi.vendormanagement.domain;

import org.junit.jupiter.api.Test;

import java.time.DayOfWeek;
import java.time.Instant;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.ZoneOffset;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

class OpeningHoursAgainstReferenceTests {

    private static final LocalDateTime MONDAY = LocalDateTime.of(2026, 9, 28, 0, 0);

    private static OpeningHours skyBuffet() {
        var late = LocalTime.of(3, 30);
        return new OpeningHours(List.of(
            new DaySchedule(DayOfWeek.MONDAY, LocalTime.of(6, 0), late),
            new DaySchedule(DayOfWeek.TUESDAY, LocalTime.of(6, 0), late),
            new DaySchedule(DayOfWeek.WEDNESDAY, LocalTime.of(6, 0), late),
            new DaySchedule(DayOfWeek.THURSDAY, LocalTime.of(6, 0), late),
            new DaySchedule(DayOfWeek.FRIDAY, LocalTime.of(10, 0), late),
            new DaySchedule(DayOfWeek.SATURDAY, LocalTime.of(10, 0), late),
            new DaySchedule(DayOfWeek.SUNDAY, LocalTime.of(10, 0), late)));
    }

    private static boolean referenceIsOpen(OpeningHours hours, LocalDateTime moment) {
        for (DaySchedule schedule : hours.days()) {
            for (int weekOffset = -1; weekOffset <= 1; weekOffset++) {
                var date = moment.toLocalDate().with(java.time.temporal.TemporalAdjusters.previousOrSame(schedule.day()))
                    .plusWeeks(weekOffset);
                var opens = date.atTime(schedule.opensAt());
                var closes = schedule.closesNextDay() ? date.plusDays(1).atTime(schedule.closesAt()) : date.atTime(schedule.closesAt());
                if (!moment.isBefore(opens) && moment.isBefore(closes)) {
                    return true;
                }
            }
        }
        return false;
    }

    @Test
    void everyMinuteOfTheWeekMatchesAnIndependentReference() {
        var hours = skyBuffet();
        for (int minute = 0; minute < 7 * 24 * 60; minute++) {
            var moment = MONDAY.plusMinutes(minute);
            var instant = moment.toInstant(ZoneOffset.UTC);

            assertThat(hours.isOpenAt(instant, ZoneOffset.UTC))
                .as("at %s", moment)
                .isEqualTo(referenceIsOpen(hours, moment));
        }
    }

    @Test
    void theNextOpeningIsAlwaysInTheFutureAndOpen() {
        var hours = skyBuffet();
        for (int minute = 0; minute < 7 * 24 * 60; minute += 7) {
            Instant now = MONDAY.plusMinutes(minute).toInstant(ZoneOffset.UTC);

            var next = hours.nextOpeningAfter(now, ZoneOffset.UTC);

            assertThat(next).isAfter(now);
            assertThat(hours.isOpenAt(next, ZoneOffset.UTC)).isTrue();
        }
    }
}
