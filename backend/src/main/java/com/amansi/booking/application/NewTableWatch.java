package com.amansi.booking.application;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.UUID;

public record NewTableWatch(UUID locationId, LocalDate date, int partySize, LocalTime from, LocalTime until) {
}
