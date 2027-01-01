package com.amansi.booking.application;

import com.amansi.booking.domain.Booking;
import com.amansi.booking.domain.BookingRepository;
import com.amansi.booking.domain.BookingTableRepository;
import com.amansi.booking.domain.GuestVisitReader;
import com.amansi.booking.domain.VendorBookingView;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.application.BookableTable;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.jspecify.annotations.Nullable;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.Collection;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.function.Consumer;

@Service
public class VendorBookingService {

    private final BookingRepository repository;
    private final BookingTableRepository tables;
    private final GuestVisitReader visits;
    private final BookingSeats seats;
    private final BookingLocationQueryService locations;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public VendorBookingService(
            BookingRepository repository, BookingTableRepository tables, GuestVisitReader visits, BookingSeats seats,
            BookingLocationQueryService locations, ApplicationEventPublisher events, Clock clock) {
        this.events = events;
        this.repository = repository;
        this.tables = tables;
        this.visits = visits;
        this.seats = seats;
        this.locations = locations;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.BOOKING_READ)
    public Page<Booking> list(VendorBookingView view, PageRequest pageRequest) {
        return repository.listForBusiness(view, clock.instant(), pageRequest);
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.BOOKING_READ)
    public Map<VendorBookingView, Long> counts() {
        return repository.countsForBusiness(clock.instant());
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.BOOKING_READ)
    public Booking get(UUID bookingId) {
        return load(bookingId);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.BOOKING_UPDATE)
    public Booking accept(UUID bookingId, @Nullable Set<UUID> chosenTables) {
        return apply(bookingId, booking -> {
            var available = seats.lockedFor(booking);
            var held = chosenTables == null ? available.proposed() : available.confirmed(chosenTables);
            booking.accept(clock.instant());
            tables.hold(booking, held);
        });
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.BOOKING_UPDATE)
    public Booking moveTo(UUID bookingId, Set<UUID> chosenTables, UUID staffId, @Nullable String word) {
        var booking = load(bookingId);
        var available = seats.lockedFor(booking);
        booking.requireSeated(clock.instant());
        if (!repository.update(booking, booking.status())) {
            throw changedMeanwhile();
        }
        var held = available.confirmed(chosenTables);
        if (held.equals(Set.copyOf(tables.tablesOf(List.of(bookingId)).getOrDefault(bookingId, List.of())))) {
            return booking;
        }
        tables.move(booking, held, clock.instant());
        tellTheCustomer(booking, staffId, word);
        return booking;
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.BOOKING_READ)
    public List<TableChoice> tableChoices(UUID bookingId) {
        return seats.lockedFor(load(bookingId)).choices();
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.BOOKING_READ)
    public Map<UUID, List<BookableTable>> tablesOf(Collection<UUID> bookingIds) {
        return TablesByBooking.of(tables.tablesOf(bookingIds), locations::ownTables);
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.BOOKING_READ)
    public Map<UUID, Integer> visitsBefore(Collection<UUID> bookingIds) {
        return visits.visitsBefore(bookingIds);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.BOOKING_UPDATE)
    public Booking decline(UUID bookingId, String reason) {
        return apply(bookingId, booking -> booking.decline(clock.instant(), reason));
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.BOOKING_UPDATE)
    public Booking cancel(UUID bookingId, String reason) {
        return apply(bookingId, booking -> booking.cancelByRestaurant(clock.instant(), reason));
    }

    private void tellTheCustomer(Booking booking, UUID staffId, @Nullable String word) {
        var customer = booking.customerId();
        if (customer == null) {
            return;
        }
        var numbers = tablesOf(List.of(booking.id())).get(booking.id()).stream().map(BookableTable::number).toList();
        events.publishEvent(new BookingTableChanged(
            UUID.randomUUID(), booking.id(), customer, booking.businessId(), staffId, booking.businessDisplayName(),
            booking.locationName(), booking.startsAt(), numbers, word == null || word.isBlank() ? null : word.strip()));
    }

    private Booking load(UUID bookingId) {
        return repository.findById(bookingId).orElseThrow(() -> new ResourceNotFoundException("booking not found"));
    }

    private Booking apply(UUID bookingId, Consumer<Booking> transition) {
        var booking = load(bookingId);
        var previous = booking.status();
        transition.accept(booking);
        if (!repository.update(booking, previous)) {
            throw changedMeanwhile();
        }
        var customer = booking.customerId();
        if (customer == null) {
            return booking;
        }
        events.publishEvent(new BookingStatusChanged(
            customer, booking.businessDisplayName(), booking.locationName(), booking.startsAt(), booking.status(),
            booking.reason()));
        events.publishEvent(new BookingProgressed(booking.id()));
        return booking;
    }

    private static ConflictException changedMeanwhile() {
        return new ConflictException("the booking changed while it was being updated, please refresh");
    }
}
