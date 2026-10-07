package com.amansi.vendormanagement.application;

import java.time.DayOfWeek;
import java.time.LocalTime;
import org.springframework.modulith.NamedInterface;

@NamedInterface
public record DayHours(DayOfWeek day, LocalTime opensAt, LocalTime closesAt) {
}
