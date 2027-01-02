package com.amansi.booking.application;

import com.amansi.booking.domain.BookingCapacityReader;
import com.amansi.booking.domain.BookingRepository;
import com.amansi.booking.domain.BookingRuleViolation;
import com.amansi.booking.domain.BookingRuleViolationReason;
import com.amansi.booking.domain.PartyProposal;
import com.amansi.vendormanagement.application.BookableLocation;
import com.amansi.vendormanagement.application.BookableTable;
import org.springframework.stereotype.Component;

import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

@Component
class PartySeats {

    private final BookingRepository bookings;
    private final BookingCapacityReader capacity;

    PartySeats(BookingRepository bookings, BookingCapacityReader capacity) {
        this.bookings = bookings;
        this.capacity = capacity;
    }

    Set<UUID> lockedFor(PartyProposal proposal, int partySize, BookableLocation location) {
        bookings.lockLocation(location.id());
        var startsAt = proposal.startsAt();
        var endsAt = startsAt.plus(location.visit());
        var occupancy = capacity.occupancyBetween(location.id(), startsAt, endsAt, null);
        if (proposal.wholeAddress()) {
            if (occupancy.hasGuestsBetween(startsAt, endsAt)) {
                throw new BookingRuleViolation(
                    BookingRuleViolationReason.TABLE_TAKEN, "another booking is accepted at the same time");
            }
            return location.seating().tables().stream().map(BookableTable::id).collect(Collectors.toSet());
        }
        var need = new SeatNeed(location.id(), startsAt, endsAt, partySize, null);
        var seats = new SeatsForBooking(need, location.seating(), occupancy);
        return location.seating().usesTables() ? seats.confirmed(proposal.tables()) : seats.proposed();
    }
}
