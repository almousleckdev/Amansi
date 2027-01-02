package com.amansi.booking.application;

import com.amansi.booking.domain.TableWatch;
import com.amansi.booking.domain.TableWatchNight;
import com.amansi.booking.domain.TableWatchScanRepository;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.util.HashMap;
import java.util.List;

@Service
public class TableWatchScanService {

    private final TableWatchScanRepository watches;
    private final BookingLocationQueryService locations;
    private final BookingSlotService slots;
    private final TransactionTemplate transaction;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    TableWatchScanService(
            TableWatchScanRepository watches, BookingLocationQueryService locations, BookingSlotService slots,
            @Qualifier("adminTransactionTemplate") TransactionTemplate transaction, ApplicationEventPublisher events, Clock clock) {
        this.watches = watches;
        this.locations = locations;
        this.slots = slots;
        this.transaction = transaction;
        this.events = events;
        this.clock = clock;
    }

    public void scan() {
        var now = clock.instant();
        var zone = BookingLocationQueryService.operatingZone();
        watches.removeBefore(LocalDate.ofInstant(now, zone));
        if (TableWatchNight.isAt(now, zone)) {
            return;
        }
        var found = new HashMap<TableWish, List<SlotAvailability>>();
        for (var watch : watches.claimToCheck(now)) {
            var offered = found.computeIfAbsent(TableWish.of(watch), this::slotsOf);
            offered.stream()
                .filter(slot -> slot.available() && watch.covers(slot.startsAt(), zone))
                .findFirst()
                .ifPresentOrElse(slot -> tell(watch, slot.startsAt()), () -> watches.tableTaken(watch.id()));
        }
    }

    private List<SlotAvailability> slotsOf(TableWish wish) {
        return locations.find(wish.locationId())
            .filter(location -> location.takesBookings() && wish.partySize() <= location.largestParty())
            .map(location -> slots.slotsFor(wish.locationId(), wish.day(), wish.partySize()))
            .orElse(List.of());
    }

    private void tell(TableWatch watch, Instant startsAt) {
        transaction.executeWithoutResult(status -> {
            if (watches.claimOpening(watch.id(), startsAt)) {
                events.publishEvent(new TableOpened(
                    watch.customerId(), watch.locationId(), watch.businessName(), watch.locationName(), startsAt,
                    watch.partySize()));
            }
        });
    }
}
