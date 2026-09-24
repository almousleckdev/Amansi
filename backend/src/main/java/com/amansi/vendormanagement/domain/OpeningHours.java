package com.amansi.vendormanagement.domain;

import java.time.DayOfWeek;
import java.time.LocalTime;
import java.util.Arrays;
import java.util.HashSet;
import java.util.List;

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
}
