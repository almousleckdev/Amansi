package com.amansi.booking.application;

import com.amansi.booking.domain.Booking;
import com.amansi.booking.domain.BookingRepository;
import com.amansi.booking.domain.BookingTableRepository;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.function.Consumer;

@Service
public class BookingAttendanceService {

    private final BookingRepository repository;
    private final BookingTableRepository tables;
    private final BookingSeats seats;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public BookingAttendanceService(
            BookingRepository repository, BookingTableRepository tables, BookingSeats seats,
            ApplicationEventPublisher events, Clock clock) {
        this.repository = repository;
        this.tables = tables;
        this.seats = seats;
        this.events = events;
        this.clock = clock;
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.BOOKING_UPDATE)
    public Booking arrived(UUID bookingId, UUID staffId) {
        return record(bookingId, booking ->
            booking.markArrived(clock.instant(), staffId, BookingLocationQueryService.operatingZone()));
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.BOOKING_UPDATE)
    public Booking didNotCome(UUID bookingId, UUID staffId) {
        return record(bookingId, booking ->
            booking.markNoShow(clock.instant(), staffId, BookingLocationQueryService.operatingZone()));
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.BOOKING_UPDATE)
    public Booking left(UUID bookingId) {
        return record(bookingId, booking -> booking.leave(clock.instant()));
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.BOOKING_UPDATE)
    public Booking cleared(UUID bookingId) {
        return record(bookingId, booking ->
            booking.clearAttendance(clock.instant(), BookingLocationQueryService.operatingZone()));
    }

    private Booking record(UUID bookingId, Consumer<Booking> change) {
        repository.lockLocation(load(bookingId).locationId());
        var booking = load(bookingId);
        change.accept(booking);
        if (!repository.saveOutcome(booking)) {
            throw new ConflictException("the booking changed while it was being updated, please refresh");
        }
        if (booking.keepsItsTable(clock.instant())) {
            takeTablesBack(booking);
        } else {
            tables.free(booking.id());
        }
        if (booking.customerId() != null) {
            events.publishEvent(new BookingProgressed(booking.id()));
            events.publishEvent(BookingAttendanceRecorded.of(booking));
        }
        return booking;
    }

    private void takeTablesBack(Booking booking) {
        var earlier = tables.tablesOf(List.of(booking.id())).getOrDefault(booking.id(), List.of());
        if (seats.lockedFor(booking).areFree(earlier)) {
            tables.hold(booking, Set.copyOf(earlier));
        } else {
            tables.forget(booking.id());
        }
    }

    private Booking load(UUID bookingId) {
        return repository.findById(bookingId).orElseThrow(() -> new ResourceNotFoundException("booking not found"));
    }
}
