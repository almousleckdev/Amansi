package com.amansi.booking.domain;

import java.time.LocalDate;
import java.util.UUID;

public record PeakOfDay(UUID locationId, LocalDate day, int people) {
}
