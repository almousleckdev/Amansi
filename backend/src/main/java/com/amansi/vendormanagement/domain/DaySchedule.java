package com.amansi.vendormanagement.domain;

import java.time.DayOfWeek;
import java.time.LocalTime;

public record DaySchedule(DayOfWeek day, LocalTime opensAt, LocalTime closesAt) {

    public DaySchedule {
        if (opensAt.equals(closesAt)) {
            throw new IllegalArgumentException("opening and closing time must differ on " + day);
        }
    }

    public boolean closesNextDay() {
        return closesAt.isBefore(opensAt);
    }
}
