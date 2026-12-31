package com.amansi.booking.application;

import com.amansi.booking.domain.BookingCapacityReader;
import com.amansi.booking.domain.BookingSlot;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@Service
public class BookingSlotService {

    private final BookingLocationQueryService locations;
    private final BookingCapacityReader capacity;
    private final BookingPolicies policies;
    private final BookingTransactions transactions;
    private final Clock clock;

    public BookingSlotService(
            BookingLocationQueryService locations, BookingCapacityReader capacity, BookingPolicies policies,
            BookingTransactions transactions, Clock clock) {
        this.locations = locations;
        this.capacity = capacity;
        this.policies = policies;
        this.transactions = transactions;
        this.clock = clock;
    }

    public List<SlotAvailability> slotsFor(UUID locationId, LocalDate date, int partySize) {
        return slotsFor(locationId, date, partySize, null);
    }

    public List<SlotAvailability> slotsFor(
            UUID locationId, LocalDate date, int partySize, @Nullable UUID ownBookingId) {
        if (ownBookingId != null) {
            transactions.get(ownBookingId);
        }
        var location = locations.find(locationId)
            .orElseThrow(() -> new ResourceNotFoundException("location not found: " + locationId));
        var policy = policies.of(location);
        policy.requirePartySize(partySize);
        if (!location.takesBookings()) {
            return List.of();
        }
        var zone = location.zone();
        var now = clock.instant();
        var dayStart = date.atStartOfDay(zone);
        var occupancy = capacity.occupancyBetween(
            locationId, dayStart.toInstant(), dayStart.plusDays(1).toInstant().plus(policy.visit()), ownBookingId);
        var plan = SeatingPlans.of(location.seating());
        var slots = new ArrayList<SlotAvailability>();
        for (var moment = dayStart; moment.toLocalDate().equals(date); moment = moment.plus(BookingSlot.STEP)) {
            var startsAt = moment.toInstant();
            if (!location.welcomesArrivalAt(startsAt)) {
                continue;
            }
            var endsAt = startsAt.plus(policy.visit());
            var free = policy.isWithinWindow(now, startsAt) && plan.hasRoomFor(partySize, occupancy, startsAt, endsAt);
            slots.add(new SlotAvailability(startsAt, free, plan.seatsLeft(occupancy, startsAt, endsAt)));
        }
        return slots;
    }
}
