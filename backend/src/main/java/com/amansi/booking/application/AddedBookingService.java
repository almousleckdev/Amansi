package com.amansi.booking.application;

import com.amansi.booking.domain.Booking;
import com.amansi.booking.domain.BookingRepository;
import com.amansi.booking.domain.BookingRuleViolation;
import com.amansi.booking.domain.BookingRuleViolationReason;
import com.amansi.booking.domain.BookingSlot;
import com.amansi.booking.domain.BookingTableRepository;
import com.amansi.platform.api.RequestAlreadyUsedException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.vendormanagement.application.BookableLocation;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;
import java.util.UUID;

@Service
public class AddedBookingService {

    private final BookingLocationQueryService locations;
    private final BookingPolicies policies;
    private final BookingRepository repository;
    private final BookingTableRepository tables;
    private final BookingSeats seats;
    private final DaySlots days;
    private final Clock clock;

    public AddedBookingService(
            BookingLocationQueryService locations, BookingPolicies policies, BookingRepository repository,
            BookingTableRepository tables, BookingSeats seats, DaySlots days, Clock clock) {
        this.locations = locations;
        this.policies = policies;
        this.repository = repository;
        this.tables = tables;
        this.seats = seats;
        this.days = days;
        this.clock = clock;
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.BOOKING_UPDATE)
    public Booking add(AddedBooking request) {
        var location = location(request.locationId());
        var booking = Booking.addedByRestaurant(
            request.guest(), location.businessId(), location.id(), location.name(), location.businessDisplayName(),
            startOf(location, request.date(), request.time()), location.visit(), request.partySize(),
            request.contactPhone(), clock.instant());
        var available = seats.lockedFor(booking);
        var recorded = repository.findByRequestId(request.guest().requestId());
        if (recorded.isPresent()) {
            return recorded.filter(booking::asksForTheSameAs).orElseThrow(RequestAlreadyUsedException::new);
        }
        requireAddable(location, booking.startsAt());
        var chosen = request.chosenTables();
        var held = chosen == null ? available.proposed() : available.confirmed(chosen);
        insert(booking, BookingSlot.containing(booking.startsAt(), location.zone()));
        tables.hold(booking, held);
        return booking;
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.BOOKING_UPDATE)
    public List<TableChoice> tableChoices(UUID locationId, LocalDate date, LocalTime time, int partySize) {
        var location = location(locationId);
        var startsAt = startOf(location, date, time);
        requireAddable(location, startsAt);
        return seats.lockedFor(new SeatNeed(locationId, startsAt, startsAt.plus(location.visit()), partySize, null))
            .choices();
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.BOOKING_UPDATE)
    public List<SlotAvailability> freeTimes(UUID locationId, LocalDate date, int partySize) {
        var location = location(locationId);
        var policy = policies.of(location);
        var now = clock.instant();
        return days.of(
            location, date, partySize, null, location::isOpenForArrivalAt,
            startsAt -> policy.isAddable(now, startsAt, location.zone()));
    }

    private void insert(Booking booking, BookingSlot slot) {
        try {
            repository.insert(booking, slot.start());
        } catch (DuplicateKeyException duplicate) {
            throw new RequestAlreadyUsedException();
        }
    }

    private BookableLocation location(UUID locationId) {
        return locations.findOwn(locationId)
            .orElseThrow(() -> new ResourceNotFoundException("location not found: " + locationId));
    }

    private static Instant startOf(BookableLocation location, LocalDate date, LocalTime time) {
        return date.atTime(time).atZone(location.zone()).toInstant();
    }

    private void requireAddable(BookableLocation location, Instant startsAt) {
        policies.of(location).requireAddable(clock.instant(), startsAt, location.zone());
        if (!location.isOpenForArrivalAt(startsAt)) {
            throw new BookingRuleViolation(
                BookingRuleViolationReason.CLOSED, "the restaurant is closed or about to close at that time");
        }
    }
}
