package com.amansi.booking.domain;

import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.List;

public interface BookingReminderRepository {

    List<RemindedBooking> claim(BookingReminder reminder, ReminderWindow window, Instant now);

    List<DaySummary> claimSummaries(LocalDate day, ZoneId zone, Instant now);
}
