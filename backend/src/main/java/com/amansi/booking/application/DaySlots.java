package com.amansi.booking.application;

import com.amansi.booking.domain.BookingCapacityReader;
import com.amansi.booking.domain.BookingSlot;
import com.amansi.vendormanagement.application.BookableLocation;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Component;

import java.time.Instant;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.function.Predicate;

@Component
class DaySlots {

    private final BookingCapacityReader capacity;

    DaySlots(BookingCapacityReader capacity) {
        this.capacity = capacity;
    }

    List<SlotAvailability> of(
            BookableLocation location, LocalDate date, int partySize, @Nullable UUID ownBookingId,
            Predicate<Instant> offered, Predicate<Instant> bookable) {
        var visit = location.visit();
        var dayStart = date.atStartOfDay(location.zone());
        var occupancy = capacity.occupancyBetween(
            location.id(), dayStart.toInstant(), dayStart.plusDays(1).toInstant().plus(visit), ownBookingId);
        var plan = SeatingPlans.of(location.seating());
        var slots = new ArrayList<SlotAvailability>();
        for (var moment = dayStart; moment.toLocalDate().equals(date); moment = moment.plus(BookingSlot.STEP)) {
            var startsAt = moment.toInstant();
            if (!offered.test(startsAt)) {
                continue;
            }
            var endsAt = startsAt.plus(visit);
            var withinReach = bookable.test(startsAt);
            var free = withinReach && plan.hasRoomFor(partySize, occupancy, startsAt, endsAt);
            slots.add(new SlotAvailability(startsAt, withinReach, free, plan.seatsLeft(occupancy, startsAt, endsAt)));
        }
        return slots;
    }
}
