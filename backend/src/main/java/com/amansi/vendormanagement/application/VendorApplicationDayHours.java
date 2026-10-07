package com.amansi.vendormanagement.application;

import java.time.DayOfWeek;
import java.time.LocalTime;

public record VendorApplicationDayHours(DayOfWeek dayOfWeek, LocalTime opensAt, LocalTime closesAt) {
}
