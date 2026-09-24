package com.amansi.vendormanagement.domain;

import java.time.DayOfWeek;
import java.time.LocalTime;

public record DaySchedule(DayOfWeek day, LocalTime opensAt, LocalTime closesAt) {

    public DaySchedule {
        if (!opensAt.isBefore(closesAt)) {
            throw new IllegalArgumentException("opening time must be before closing time on " + day);
        }
    }
}
