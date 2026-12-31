package com.amansi.booking.application;

import com.amansi.booking.domain.Booking;
import com.amansi.booking.domain.BookingCapacityReader;
import com.amansi.booking.domain.BookingRepository;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import org.springframework.stereotype.Component;

@Component
class BookingSeats {

    private final BookingRepository repository;
    private final BookingLocationQueryService locations;
    private final BookingCapacityReader capacity;

    BookingSeats(BookingRepository repository, BookingLocationQueryService locations, BookingCapacityReader capacity) {
        this.repository = repository;
        this.locations = locations;
        this.capacity = capacity;
    }

    SeatsForBooking lockedFor(Booking booking) {
        return lockedFor(SeatNeed.of(booking));
    }

    SeatsForBooking lockedFor(SeatNeed need) {
        repository.lockLocation(need.locationId());
        return new SeatsForBooking(
            need, locations.seatingOfOwnLocation(need.locationId()),
            capacity.occupancyBetween(need.locationId(), need.startsAt(), need.endsAt(), need.bookingId()));
    }
}
