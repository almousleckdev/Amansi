package com.amansi.booking.application;

import com.amansi.booking.domain.BookingReminder;
import com.amansi.booking.domain.BookingReminderRepository;
import com.amansi.booking.domain.RemindedBooking;
import com.amansi.booking.domain.ReminderWindow;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;
import java.time.Instant;
import java.time.LocalTime;

@Service
public class BookingReminderService {

    private static final LocalTime MORNING = LocalTime.of(8, 0);
    private static final LocalTime MORNING_OVER = LocalTime.of(11, 0);

    private final BookingReminderRepository reminders;
    private final TransactionTemplate transaction;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public BookingReminderService(
            BookingReminderRepository reminders, @Qualifier("adminTransactionTemplate") TransactionTemplate transaction,
            ApplicationEventPublisher events, Clock clock) {
        this.reminders = reminders;
        this.transaction = transaction;
        this.events = events;
        this.clock = clock;
    }

    public void remind() {
        var now = clock.instant();
        for (var reminder : BookingReminder.values()) {
            reminder.windowAt(now, BookingLocationQueryService.operatingZone())
                .ifPresent(window -> transaction.executeWithoutResult(status -> send(reminder, window, now)));
        }
        sumUpTheDay(now);
    }

    private void send(BookingReminder reminder, ReminderWindow window, Instant now) {
        reminders.claim(reminder, window, now).forEach(booking -> events.publishEvent(due(reminder, booking)));
    }

    private void sumUpTheDay(Instant now) {
        var zone = BookingLocationQueryService.operatingZone();
        var local = now.atZone(zone);
        if (local.toLocalTime().isBefore(MORNING) || !local.toLocalTime().isBefore(MORNING_OVER)) {
            return;
        }
        transaction.executeWithoutResult(status -> reminders.claimSummaries(local.toLocalDate(), zone, now)
            .forEach(day -> events.publishEvent(new BookingDaySummary(
                day.businessId(), day.locationName(), day.bookings(), day.guests(), day.firstStartsAt()))));
    }

    private static BookingReminderDue due(BookingReminder reminder, RemindedBooking booking) {
        return new BookingReminderDue(
            reminder, booking.id(), booking.customerId(), booking.businessId(), booking.businessName(),
            booking.locationName(), booking.startsAt(), booking.partySize());
    }
}
