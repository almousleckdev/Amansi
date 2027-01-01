package com.amansi.booking.interfaces;

import com.amansi.booking.application.BookingService;
import com.amansi.booking.domain.Booking;
import org.springframework.stereotype.Component;

import java.util.List;

@Component
class CustomerBookingAssembler {

    private final BookingService bookings;

    CustomerBookingAssembler(BookingService bookings) {
        this.bookings = bookings;
    }

    CustomerBookingResponse describe(Booking booking) {
        return describe(List.of(booking)).getFirst();
    }

    List<CustomerBookingResponse> describe(List<Booking> described) {
        var seated = bookings.tablesOf(described);
        return described.stream()
            .map(booking -> CustomerBookingResponse.from(
                booking, seated.tables().getOrDefault(booking.id(), List.of()), seated.moves().get(booking.id())))
            .toList();
    }
}
