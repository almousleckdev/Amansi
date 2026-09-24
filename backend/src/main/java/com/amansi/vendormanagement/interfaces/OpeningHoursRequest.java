package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.domain.DaySchedule;
import jakarta.validation.constraints.NotNull;

import java.time.DayOfWeek;
import java.time.LocalTime;

public record OpeningHoursRequest(@NotNull DayOfWeek dayOfWeek, @NotNull LocalTime opensAt, @NotNull LocalTime closesAt) {

    public DaySchedule toDomain() {
        return new DaySchedule(dayOfWeek, opensAt, closesAt);
    }
}
