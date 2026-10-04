package com.amansi.booking.application;

import com.amansi.booking.domain.BookingCapacityReader;
import com.amansi.booking.domain.BookingPolicy;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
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
    private final BookingPolicy policy;
    private final Clock clock;

    public BookingSlotService(
            BookingLocationQueryService locations, BookingCapacityReader capacity, BookingPolicy policy, Clock clock) {
        this.locations = locations;
        this.capacity = capacity;
        this.policy = policy;
        this.clock = clock;
    }

    public List<SlotAvailability> slotsFor(UUID locationId, LocalDate date, int partySize) {
        policy.requirePartySize(partySize);
        var location = locations.find(locationId)
            .orElseThrow(() -> new ResourceNotFoundException("location not found: " + locationId));
        if (!location.takesBookings()) {
            return List.of();
        }
        var zone = location.zone();
        var now = clock.instant();
        var dayStart = date.atStartOfDay(zone);
        var guests = capacity.acceptedGuestsBySlot(locationId, dayStart.toInstant(), dayStart.plusDays(1).toInstant());
        var slots = new ArrayList<SlotAvailability>();
        for (var moment = dayStart; moment.toLocalDate().equals(date); moment = moment.plusHours(1)) {
            var startsAt = moment.toInstant();
            if (!location.isOpenAt(startsAt)) {
                continue;
            }
            var remaining = Math.max(0, location.capacityPerSlot() - guests.getOrDefault(startsAt, 0));
            slots.add(new SlotAvailability(
                startsAt, policy.isWithinWindow(now, startsAt) && remaining >= partySize, remaining));
        }
        return slots;
    }
}
