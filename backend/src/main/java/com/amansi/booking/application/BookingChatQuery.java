package com.amansi.booking.application;

import com.amansi.booking.domain.BookingContact;
import com.amansi.booking.domain.BookingContactReader;
import com.amansi.vendormanagement.application.DiningTableNumberQuery;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@NamedInterface
@Service
public class BookingChatQuery {

    private final BookingContactReader reader;
    private final DiningTableNumberQuery tables;
    private final Clock clock;

    BookingChatQuery(BookingContactReader reader, DiningTableNumberQuery tables, Clock clock) {
        this.reader = reader;
        this.tables = tables;
        this.clock = clock;
    }

    public Optional<BookingContact> find(UUID bookingId) {
        return reader.find(bookingId, clock.instant());
    }

    public List<Integer> tableNumbersOf(BookingContact booking) {
        return tables.numbersOf(booking.tableIds());
    }

    public Optional<BookingContact> nextOpenBetween(UUID customerId, UUID businessId) {
        return reader.nextOpenBetween(customerId, businessId, clock.instant());
    }
}
