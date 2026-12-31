package com.amansi.vendormanagement.domain;

import java.time.DayOfWeek;
import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.ZoneId;
import java.util.Arrays;
import java.util.HashSet;
import java.util.List;
import java.util.Optional;
import java.util.stream.IntStream;

public record OpeningHours(List<DaySchedule> days) {

    public OpeningHours {
        if (days.isEmpty()) {
            throw new IllegalArgumentException("a location must be open at least one day a week");
        }
        var seen = new HashSet<DayOfWeek>();
        for (DaySchedule schedule : days) {
            if (!seen.add(schedule.day())) {
                throw new IllegalArgumentException("duplicate opening hours for " + schedule.day());
            }
        }
        days = List.copyOf(days);
    }

    public static OpeningHours everyDay(LocalTime opensAt, LocalTime closesAt) {
        return new OpeningHours(Arrays.stream(DayOfWeek.values())
            .map(day -> new DaySchedule(day, opensAt, closesAt))
            .toList());
    }

    public boolean isOpenAt(Instant instant, ZoneId zone) {
        return serviceDayAt(instant, zone).isPresent();
    }

    public Optional<LocalDate> serviceDayAt(Instant instant, ZoneId zone) {
        var now = instant.atZone(zone);
        var time = now.toLocalTime();
        var today = scheduleFor(now.getDayOfWeek());
        if (today.isPresent() && isWithinToday(today.get(), time)) {
            return Optional.of(now.toLocalDate());
        }
        return scheduleFor(now.getDayOfWeek().minus(1))
            .filter(yesterday -> yesterday.closesNextDay() && time.isBefore(yesterday.closesAt()))
            .map(yesterday -> now.toLocalDate().minusDays(1));
    }

    public Instant nextOpeningAfter(Instant instant, ZoneId zone) {
        var today = instant.atZone(zone).toLocalDate();
        return IntStream.rangeClosed(0, 7)
            .mapToObj(today::plusDays)
            .flatMap(date -> scheduleFor(date.getDayOfWeek()).stream()
                .map(schedule -> date.atTime(schedule.opensAt()).atZone(zone).toInstant()))
            .filter(opening -> opening.isAfter(instant))
            .findFirst()
            .orElseThrow();
    }

    private Optional<DaySchedule> scheduleFor(DayOfWeek day) {
        return days.stream().filter(schedule -> schedule.day() == day).findFirst();
    }

    private static boolean isWithinToday(DaySchedule schedule, LocalTime time) {
        if (time.isBefore(schedule.opensAt())) {
            return false;
        }
        return schedule.closesNextDay() || time.isBefore(schedule.closesAt());
    }
}
