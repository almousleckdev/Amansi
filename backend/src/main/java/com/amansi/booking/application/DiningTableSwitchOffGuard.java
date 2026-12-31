package com.amansi.booking.application;

import com.amansi.booking.domain.BookingRepository;
import com.amansi.booking.domain.BookingTableRepository;
import com.amansi.platform.api.ConflictException;
import com.amansi.vendormanagement.application.DiningTableSwitchOffRequested;
import org.springframework.context.event.EventListener;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.util.Map;

@Component
class DiningTableSwitchOffGuard {

    private final BookingRepository bookings;
    private final BookingTableRepository tables;
    private final Clock clock;

    DiningTableSwitchOffGuard(BookingRepository bookings, BookingTableRepository tables, Clock clock) {
        this.bookings = bookings;
        this.tables = tables;
        this.clock = clock;
    }

    @EventListener
    void on(DiningTableSwitchOffRequested event) {
        bookings.lockLocation(event.locationId());
        var coming = tables.comingAt(event.tableId(), clock.instant());
        if (!coming.isEmpty()) {
            throw new ConflictException(
                "this table still has coming bookings", "TABLE_HAS_BOOKINGS", Map.of("bookings", coming));
        }
    }
}
