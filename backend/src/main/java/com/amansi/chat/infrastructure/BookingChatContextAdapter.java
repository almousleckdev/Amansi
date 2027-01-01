package com.amansi.chat.infrastructure;

import com.amansi.booking.application.BookingChatQuery;
import com.amansi.booking.domain.BookingContact;
import com.amansi.chat.domain.BookingChatContext;
import com.amansi.chat.domain.BookingChatContextProvider;
import org.springframework.stereotype.Component;

import java.util.Optional;
import java.util.UUID;

@Component
class BookingChatContextAdapter implements BookingChatContextProvider {

    private final BookingChatQuery bookings;

    BookingChatContextAdapter(BookingChatQuery bookings) {
        this.bookings = bookings;
    }

    @Override
    public Optional<BookingChatContext> of(UUID bookingId) {
        return bookings.find(bookingId).map(this::contextOf);
    }

    @Override
    public Optional<BookingChatContext> nextOpenBetween(UUID customerId, UUID businessId) {
        return bookings.nextOpenBetween(customerId, businessId).map(this::contextOf);
    }

    private BookingChatContext contextOf(BookingContact booking) {
        return new BookingChatContext(
            booking.bookingId(), booking.customerId(), booking.businessId(), booking.startsAt(), booking.partySize(),
            booking.accepted(), bookings.tableNumbersOf(booking), booking.open());
    }
}
