package com.amansi.vendormanagement.interfaces;

import java.time.DayOfWeek;
import java.time.LocalTime;

public record DayHours(DayOfWeek dayOfWeek, LocalTime opensAt, LocalTime closesAt) {
}
