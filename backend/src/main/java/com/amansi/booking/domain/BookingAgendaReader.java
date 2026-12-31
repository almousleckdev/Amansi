package com.amansi.booking.domain;

import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.List;
import java.util.UUID;

public interface BookingAgendaReader {

    List<UUID> acceptedStartingBetween(UUID locationId, Instant from, Instant to);

    List<LocalDate> bookedDaysFrom(UUID locationId, Instant from, ZoneId zone);
}
