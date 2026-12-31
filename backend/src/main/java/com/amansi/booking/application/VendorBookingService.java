package com.amansi.booking.application;

import com.amansi.booking.domain.BookingRuleViolationReason;
import com.amansi.booking.domain.Booking;
import com.amansi.booking.domain.BookingCapacityReader;
import com.amansi.booking.domain.BookingRepository;
import com.amansi.booking.domain.VendorBookingView;
import com.amansi.platform.api.ConflictException;
import com.amansi.booking.domain.BookingRuleViolation;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.Map;
import java.util.UUID;
import java.util.function.Consumer;

@Service
public class VendorBookingService {

    private final BookingRepository repository;
    private final BookingCapacityReader capacity;
    private final BookingLocationQueryService locations;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public VendorBookingService(
            BookingRepository repository, BookingCapacityReader capacity, BookingLocationQueryService locations,
            ApplicationEventPublisher events, Clock clock) {
        this.events = events;
        this.repository = repository;
        this.capacity = capacity;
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
    public Booking accept(UUID bookingId) {
        return apply(bookingId, booking -> {
            repository.lockLocation(booking.locationId());
            var guests = capacity.occupancyBetween(booking.locationId(), booking.startsAt(), booking.endsAt(), null)
                .mostGuestsBetween(booking.startsAt(), booking.endsAt());
            if (guests + booking.partySize() > locations.capacityOfOwnLocation(booking.locationId())) {
                throw new BookingRuleViolation(
                    BookingRuleViolationReason.SLOT_FULL, "accepting this booking would exceed the seats for that time slot");
            }
            booking.accept(clock.instant());
        });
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
            throw new ConflictException("the booking changed while it was being updated, please refresh");
        }
        events.publishEvent(new BookingStatusChanged(
            booking.customerId(), booking.businessDisplayName(), booking.locationName(), booking.startsAt(), booking.status(),
            booking.reason()));
        return booking;
    }
}
