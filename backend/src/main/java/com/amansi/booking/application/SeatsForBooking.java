package com.amansi.booking.application;

import com.amansi.booking.domain.Booking;
import com.amansi.booking.domain.BookingRuleViolation;
import com.amansi.booking.domain.BookingRuleViolationReason;
import com.amansi.booking.domain.SeatOccupancy;
import com.amansi.booking.domain.SeatingPlan;
import com.amansi.vendormanagement.application.BookableTable;
import com.amansi.vendormanagement.application.LocationSeating;

import java.util.Collection;
import java.util.Comparator;
import java.util.List;
import java.util.Set;
import java.util.UUID;

final class SeatsForBooking {

    private final Booking booking;
    private final LocationSeating seating;
    private final SeatingPlan plan;
    private final SeatOccupancy occupancy;

    SeatsForBooking(Booking booking, LocationSeating seating, SeatOccupancy occupancy) {
        this.booking = booking;
        this.seating = seating;
        this.plan = SeatingPlans.of(seating);
        this.occupancy = occupancy;
    }

    Set<UUID> proposed() {
        if (!plan.hasRoomFor(booking.partySize(), occupancy, booking.startsAt(), booking.endsAt())) {
            throw new BookingRuleViolation(
                BookingRuleViolationReason.SLOT_FULL, "accepting this booking would exceed the seats for that time slot");
        }
        return plan.propose(booking.partySize(), occupancy, booking.startsAt(), booking.endsAt());
    }

    Set<UUID> confirmed(Set<UUID> chosen) {
        plan.requireSeats(chosen, booking.partySize(), occupancy, booking.startsAt(), booking.endsAt());
        return chosen;
    }

    boolean areFree(Collection<UUID> tables) {
        return plan.freeTables(occupancy, booking.startsAt(), booking.endsAt()).containsAll(tables);
    }

    List<TableChoice> choices() {
        var free = plan.freeTables(occupancy, booking.startsAt(), booking.endsAt());
        var proposed = plan.propose(booking.partySize(), occupancy, booking.startsAt(), booking.endsAt());
        return seating.tables().stream()
            .sorted(Comparator.comparingInt(BookableTable::number))
            .map(table -> new TableChoice(table, free.contains(table.id()), proposed.contains(table.id())))
            .toList();
    }
}
