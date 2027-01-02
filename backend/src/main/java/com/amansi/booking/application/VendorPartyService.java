package com.amansi.booking.application;

import com.amansi.booking.domain.BookingRuleViolation;
import com.amansi.booking.domain.BookingRuleViolationReason;
import com.amansi.booking.domain.GuestVisitReader;
import com.amansi.booking.domain.PartyProposal;
import com.amansi.booking.domain.PartyRequest;
import com.amansi.booking.domain.PartyRequestRepository;
import com.amansi.booking.domain.PartyRule;
import com.amansi.booking.domain.PartyView;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.application.BookableLocation;
import com.amansi.vendormanagement.application.BookableTable;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

@Service
public class VendorPartyService {

    private final PartyRequestRepository parties;
    private final PartySeats partySeats;
    private final BookingSeats seats;
    private final BookingLocationQueryService locations;
    private final GuestVisitReader visits;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    VendorPartyService(
            PartyRequestRepository parties, PartySeats partySeats, BookingSeats seats,
            BookingLocationQueryService locations, GuestVisitReader visits, ApplicationEventPublisher events, Clock clock) {
        this.parties = parties;
        this.partySeats = partySeats;
        this.seats = seats;
        this.locations = locations;
        this.visits = visits;
        this.events = events;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.BOOKING_READ)
    public Page<PartyRequest> list(PartyView view, PageRequest pageRequest) {
        return parties.list(view, pageRequest);
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.BOOKING_READ)
    public PartyRequest get(UUID partyId) {
        return parties.findById(partyId).orElseThrow(VendorPartyService::notFound);
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.BOOKING_READ)
    public Map<UUID, List<BookableTable>> tablesOf(List<PartyRequest> described) {
        return PartyTables.of(described, locations::ownTables);
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.BOOKING_READ)
    public Map<UUID, Integer> visitsOf(List<PartyRequest> described) {
        return visits.visitsOf(described.stream().map(PartyRequest::customerId).distinct().toList());
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.BOOKING_UPDATE)
    public List<TableChoice> tableChoices(UUID partyId, LocalTime time) {
        var party = get(partyId);
        var location = location(party);
        var startsAt = startOf(party, time, location);
        return seats.lockedFor(new SeatNeed(
            location.id(), startsAt, startsAt.plus(location.visit()), party.wish().partySize(), null)).choices();
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.BOOKING_UPDATE)
    public PartyRequest propose(UUID partyId, PartyOffer offer) {
        var party = locked(partyId);
        var location = location(party);
        var startsAt = startOf(party, offer.time(), location);
        PartyRule.requireHalfHour(startsAt, location.zone());
        if (!location.isOpenForArrivalAt(startsAt)) {
            throw new BookingRuleViolation(
                BookingRuleViolationReason.CLOSED, "the restaurant is closed or about to close at that time");
        }
        var proposal = new PartyProposal(
            UUID.randomUUID(), startsAt, offer.included(), offer.pricePerPerson(), offer.wholeAddress(),
            offer.wholeAddress() ? Set.of() : offer.tables());
        var proposed = party.proposed(proposal, clock.instant(), location.zone());
        partySeats.lockedFor(proposal, party.wish().partySize(), location);
        return save(proposed, PartyStep.PROPOSED);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.BOOKING_UPDATE)
    public PartyRequest decline(UUID partyId, String reason) {
        return save(locked(partyId).declined(reason, clock.instant()), PartyStep.DECLINED);
    }

    private PartyRequest save(PartyRequest party, PartyStep step) {
        parties.update(party);
        events.publishEvent(PartyMoved.to(step, party));
        return party;
    }

    private PartyRequest locked(UUID partyId) {
        return parties.findForUpdate(partyId).orElseThrow(VendorPartyService::notFound);
    }

    private BookableLocation location(PartyRequest party) {
        var locationId = party.place().locationId();
        return locations.findOwn(locationId)
            .orElseThrow(() -> new ResourceNotFoundException("location not found: " + locationId));
    }

    private static Instant startOf(PartyRequest party, LocalTime time, BookableLocation location) {
        return LocalDate.ofInstant(party.wish().startsAt(), location.zone()).atTime(time).atZone(location.zone()).toInstant();
    }

    private static ResourceNotFoundException notFound() {
        return new ResourceNotFoundException("party request not found");
    }
}
