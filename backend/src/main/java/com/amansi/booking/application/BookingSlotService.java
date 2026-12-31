package com.amansi.booking.application;

import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

@Service
public class BookingSlotService {

    private final BookingLocationQueryService locations;
    private final DaySlots days;
    private final BookingPolicies policies;
    private final BookingTransactions transactions;
    private final Clock clock;

    public BookingSlotService(
            BookingLocationQueryService locations, DaySlots days, BookingPolicies policies,
            BookingTransactions transactions, Clock clock) {
        this.locations = locations;
        this.days = days;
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
        var now = clock.instant();
        return days.of(
            location, date, partySize, ownBookingId, location::welcomesArrivalAt,
            startsAt -> policy.isWithinWindow(now, startsAt));
    }
}
