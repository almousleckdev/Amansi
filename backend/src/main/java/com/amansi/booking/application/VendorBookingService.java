package com.amansi.booking.application;

import com.amansi.booking.domain.Booking;
import com.amansi.booking.domain.BookingRepository;
import com.amansi.booking.domain.BookingTableRepository;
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
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.function.Consumer;
import java.util.stream.Collectors;

@Service
public class VendorBookingService {

    private final BookingRepository repository;
    private final BookingTableRepository tables;
    private final BookingSeats seats;
    private final BookingLocationQueryService locations;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public VendorBookingService(
            BookingRepository repository, BookingTableRepository tables, BookingSeats seats,
            BookingLocationQueryService locations, ApplicationEventPublisher events, Clock clock) {
        this.events = events;
        this.repository = repository;
        this.tables = tables;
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
    public Booking moveTo(UUID bookingId, Set<UUID> chosenTables) {
        var booking = load(bookingId);
        var available = seats.lockedFor(booking);
        booking.requireSeated(clock.instant());
        if (!repository.update(booking, booking.status())) {
            throw changedMeanwhile();
        }
        tables.hold(booking, available.confirmed(chosenTables));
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
        var tableIds = tables.tablesOf(bookingIds);
        var known = locations.ownTables(tableIds.values().stream().flatMap(List::stream).distinct().toList());
        return tableIds.entrySet().stream().collect(Collectors.toMap(
            Map.Entry::getKey,
            entry -> entry.getValue().stream().map(known::get)
                .sorted(Comparator.comparingInt(BookableTable::number)).toList()));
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
