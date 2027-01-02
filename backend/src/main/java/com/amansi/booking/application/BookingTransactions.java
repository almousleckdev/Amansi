package com.amansi.booking.application;

import com.amansi.booking.domain.Booking;
import com.amansi.booking.domain.BookingRepository;
import com.amansi.booking.domain.BookingSlot;
import com.amansi.booking.domain.BookingTableRepository;
import com.amansi.booking.domain.TableWatchRepository;
import com.amansi.customeridentity.application.CustomerScoped;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import org.jspecify.annotations.Nullable;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.util.Collection;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.function.Consumer;

@Service
public class BookingTransactions {

    private static final Duration ARRIVAL_SEARCH = Duration.ofDays(1);

    private final BookingRepository repository;
    private final BookingTableRepository tables;
    private final TableWatchRepository watches;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public BookingTransactions(
            BookingRepository repository, BookingTableRepository tables, TableWatchRepository watches,
            ApplicationEventPublisher events, Clock clock) {
        this.events = events;
        this.repository = repository;
        this.tables = tables;
        this.watches = watches;
        this.clock = clock;
    }

    @Transactional
    @CustomerScoped
    public Booking insert(Booking booking, BookingSlot slot) {
        try {
            repository.insert(booking, slot.start());
        } catch (DuplicateKeyException duplicate) {
            throw alreadyBooked();
        }
        endWaitFor(booking);
        events.publishEvent(new BookingRequested(
            booking.businessId(), booking.locationName(), booking.startsAt(), booking.partySize()));
        return booking;
    }

    @Transactional
    @CustomerScoped
    public Booking revise(UUID bookingId, BookingSlot slot, Consumer<Booking> change) {
        var booking = repository.findById(bookingId)
            .orElseThrow(() -> new ResourceNotFoundException("booking not found"));
        var previous = booking.status();
        change.accept(booking);
        try {
            if (!repository.revise(booking, previous, slot.start())) {
                throw changedMeanwhile();
            }
        } catch (DuplicateKeyException duplicate) {
            throw alreadyBooked();
        }
        endWaitFor(booking);
        events.publishEvent(new BookingRevisedByCustomer(
            booking.businessId(), booking.locationName(), booking.startsAt(), booking.partySize()));
        events.publishEvent(new BookingProgressed(bookingId));
        return booking;
    }

    @Transactional(readOnly = true)
    @CustomerScoped
    public Page<Booking> list(@Nullable UUID locationId, PageRequest pageRequest) {
        return repository.listForCustomer(locationId, pageRequest);
    }

    @Transactional(readOnly = true)
    @CustomerScoped
    public Booking get(UUID bookingId) {
        return repository.findById(bookingId)
            .filter(booking -> !booking.hiddenByCustomer())
            .orElseThrow(() -> new ResourceNotFoundException("booking not found"));
    }

    @Transactional
    @CustomerScoped
    public void delete(UUID bookingId) {
        var booking = repository.findById(bookingId)
            .filter(found -> !found.hiddenByCustomer())
            .orElseThrow(() -> new ResourceNotFoundException("booking not found"));
        var previous = booking.status();
        booking.hideFromCustomer(clock.instant());
        if (!repository.update(booking, previous)) {
            throw changedMeanwhile();
        }
    }

    @Transactional
    @CustomerScoped
    public Booking cancel(UUID bookingId, String reason) {
        var booking = repository.findById(bookingId)
            .orElseThrow(() -> new ResourceNotFoundException("booking not found"));
        var previous = booking.status();
        booking.cancelByCustomer(clock.instant(), reason);
        if (!repository.update(booking, previous)) {
            throw changedMeanwhile();
        }
        events.publishEvent(new BookingCancelledByCustomer(
            booking.businessId(), booking.locationName(), booking.startsAt(), booking.partySize()));
        events.publishEvent(new BookingProgressed(bookingId));
        return booking;
    }

    @Transactional
    @CustomerScoped
    public Booking confirm(UUID bookingId) {
        var booking = repository.findById(bookingId)
            .orElseThrow(() -> new ResourceNotFoundException("booking not found"));
        if (!booking.confirmByCustomer(clock.instant())) {
            return booking;
        }
        if (!repository.update(booking, booking.status())) {
            throw changedMeanwhile();
        }
        events.publishEvent(new BookingConfirmedByCustomer(
            booking.businessId(), booking.locationName(), booking.startsAt(), booking.partySize()));
        return booking;
    }

    @Transactional
    @CustomerScoped
    public BookingArrival arrive(UUID customerId, UUID locationId, UUID tableId) {
        repository.lockLocation(locationId);
        var now = clock.instant();
        var zone = BookingLocationQueryService.operatingZone();
        var expected = repository.acceptedAt(locationId, now.minus(ARRIVAL_SEARCH), now.plus(ARRIVAL_SEARCH)).stream()
            .filter(booking -> booking.welcomesItsGuestAt(now, zone))
            .min(Comparator.comparing(booking -> Duration.between(now, booking.startsAt()).abs()));
        if (expected.isEmpty()) {
            return BookingArrival.NOT_EXPECTED;
        }
        var booking = expected.get();
        var held = tables.tablesOf(List.of(booking.id())).getOrDefault(booking.id(), List.of());
        if (!held.isEmpty() && !held.contains(tableId)) {
            return new BookingArrival(BookingArrivalOutcome.OTHER_TABLE, booking);
        }
        if (booking.outcome() == null) {
            booking.markArrived(now, customerId, zone);
            if (!repository.saveOutcome(booking)) {
                throw changedMeanwhile();
            }
            events.publishEvent(new BookingProgressed(booking.id()));
            events.publishEvent(BookingAttendanceRecorded.of(booking));
        }
        return new BookingArrival(BookingArrivalOutcome.ARRIVED, booking);
    }

    @Transactional(readOnly = true)
    @CustomerScoped
    public Map<UUID, List<UUID>> tablesOf(Collection<UUID> bookingIds) {
        return tables.tablesOf(bookingIds);
    }

    @Transactional(readOnly = true)
    @CustomerScoped
    public Map<UUID, Instant> tableMovesOf(Collection<UUID> bookingIds) {
        return tables.movesOf(bookingIds);
    }

    private void endWaitFor(Booking booking) {
        watches.removeFor(
            booking.locationId(), LocalDate.ofInstant(booking.startsAt(), BookingLocationQueryService.operatingZone()));
    }

    static ConflictException alreadyBooked() {
        return new ConflictException(
            "you already have a booking at this restaurant for that time", "BOOKING_ALREADY_BOOKED", Map.of());
    }

    private static ConflictException changedMeanwhile() {
        return new ConflictException("the booking changed while it was being updated, please refresh");
    }
}
