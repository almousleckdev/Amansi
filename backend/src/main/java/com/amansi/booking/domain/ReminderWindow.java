package com.amansi.booking.domain;

import java.time.Duration;
import java.time.Instant;

public record ReminderWindow(Instant startsAfter, Instant startsUpTo, Duration acceptedAhead) {
}
