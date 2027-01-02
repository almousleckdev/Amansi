package com.amansi.booking.application;

import com.amansi.booking.domain.BookingRuleViolation;
import com.amansi.booking.domain.BookingRuleViolationReason;
import com.amansi.booking.domain.TableWatch;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

@Service
public class TableWatchService {

    private final BookingLocationQueryService locations;
    private final BookingSlotService slots;
    private final TableWatchTransactions transactions;
    private final Clock clock;

    TableWatchService(
            BookingLocationQueryService locations, BookingSlotService slots, TableWatchTransactions transactions, Clock clock) {
        this.locations = locations;
        this.slots = slots;
        this.transactions = transactions;
        this.clock = clock;
    }

    public TableWatch watch(UUID customerId, NewTableWatch wanted) {
        var location = locations.find(wanted.locationId())
            .orElseThrow(() -> new ResourceNotFoundException("location not found: " + wanted.locationId()));
        if (!location.takesBookings()) {
            throw new BookingRuleViolation(BookingRuleViolationReason.NOT_ACCEPTING, "this restaurant does not take bookings");
        }
        var watch = new TableWatch(
            UUID.randomUUID(), customerId, location.businessId(), location.id(), location.businessDisplayName(),
            location.name(), wanted.date(), wanted.partySize(), wanted.from(), wanted.until(), clock.instant(), null);
        requireWorthWaiting(watch);
        return transactions.save(watch, today());
    }

    public List<TableWatch> list() {
        return transactions.comingFrom(today());
    }

    public void stop(UUID watchId) {
        transactions.remove(watchId);
    }

    private void requireWorthWaiting(TableWatch watch) {
        var wanted = slots.slotsFor(watch.locationId(), watch.day(), watch.partySize()).stream()
            .filter(slot -> watch.covers(slot.startsAt(), BookingLocationQueryService.operatingZone()))
            .toList();
        if (wanted.isEmpty()) {
            throw new BookingRuleViolation(BookingRuleViolationReason.CLOSED, "the restaurant is closed at these hours");
        }
        if (wanted.stream().noneMatch(SlotAvailability::withinReach)) {
            throw new BookingRuleViolation(
                BookingRuleViolationReason.TOO_SOON, "these hours are outside the time in which a table can be booked");
        }
        if (wanted.stream().anyMatch(SlotAvailability::available)) {
            throw new BookingRuleViolation(BookingRuleViolationReason.TABLE_IS_FREE, "a table is free at these hours");
        }
    }

    private LocalDate today() {
        return LocalDate.ofInstant(clock.instant(), BookingLocationQueryService.operatingZone());
    }
}
