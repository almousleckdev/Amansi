package com.amansi.booking.application;

import com.amansi.booking.domain.BookingRuleViolation;
import com.amansi.booking.domain.BookingRuleViolationReason;
import com.amansi.booking.domain.PartyPlace;
import com.amansi.booking.domain.PartyRequest;
import com.amansi.booking.domain.PartyRule;
import com.amansi.booking.domain.PartyView;
import com.amansi.booking.domain.PartyWish;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.application.BookableLocation;
import com.amansi.vendormanagement.application.BookableTable;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
public class PartyService {

    private final BookingLocationQueryService locations;
    private final ExtraChoice extras;
    private final PartyTransactions transactions;
    private final Clock clock;

    PartyService(
            BookingLocationQueryService locations, ExtraChoice extras, PartyTransactions transactions, Clock clock) {
        this.locations = locations;
        this.extras = extras;
        this.transactions = transactions;
        this.clock = clock;
    }

    public PartyRequest ask(UUID customerId, NewParty wanted) {
        var location = bookableLocation(wanted.locationId());
        var zone = location.zone();
        var now = clock.instant();
        var startsAt = wanted.date().atTime(wanted.time()).atZone(zone).toInstant();
        PartyRule.requireAskable(startsAt, wanted.partySize(), location.largestParty(), now, zone);
        if (!location.welcomesArrivalAt(startsAt)) {
            throw new BookingRuleViolation(
                BookingRuleViolationReason.CLOSED, "the restaurant is closed or about to close at that time");
        }
        var place = new PartyPlace(
            location.businessId(), location.id(), location.businessDisplayName(), location.name());
        var wish = new PartyWish(
            startsAt, wanted.partySize(), wanted.occasion(), wanted.message(), wanted.contactPhone(),
            extras.of(location.id(), wanted.date(), wanted.extras()));
        return transactions.insert(PartyRequest.ask(customerId, place, wish, now, zone));
    }

    public Page<PartyRequest> list(PartyView view, PageRequest pageRequest) {
        return transactions.list(view, pageRequest);
    }

    public PartyRequest get(UUID partyId) {
        return transactions.get(partyId);
    }

    public PartyRequest accept(UUID partyId, UUID proposalId) {
        var location = bookableLocation(transactions.get(partyId).place().locationId());
        return transactions.accept(partyId, proposalId, location);
    }

    public PartyRequest cancel(UUID partyId) {
        return transactions.cancel(partyId);
    }

    public Map<UUID, List<BookableTable>> tablesOf(List<PartyRequest> parties) {
        return PartyTables.of(parties, locations::tablesShownToGuests);
    }

    private BookableLocation bookableLocation(UUID locationId) {
        var location = locations.find(locationId)
            .orElseThrow(() -> new ResourceNotFoundException("location not found: " + locationId));
        if (!location.takesBookings()) {
            throw new BookingRuleViolation(BookingRuleViolationReason.NOT_ACCEPTING, "this restaurant does not take bookings");
        }
        return location;
    }
}
