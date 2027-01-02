package com.amansi.booking.application;

import com.amansi.booking.domain.Booking;
import com.amansi.booking.domain.BookingRepository;
import com.amansi.booking.domain.BookingRuleViolation;
import com.amansi.booking.domain.BookingRuleViolationReason;
import com.amansi.booking.domain.BookingSlot;
import com.amansi.booking.domain.BookingTableRepository;
import com.amansi.booking.domain.PartyRequest;
import com.amansi.booking.domain.PartyRequestRepository;
import com.amansi.booking.domain.PartyRule;
import com.amansi.booking.domain.PartyStatus;
import com.amansi.booking.domain.PartyView;
import com.amansi.booking.domain.TableWatchRepository;
import com.amansi.customeridentity.application.CustomerScoped;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.application.BookableLocation;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.LocalDate;
import java.util.Map;
import java.util.UUID;

@Component
public class PartyTransactions {

    private final PartyRequestRepository parties;
    private final PartySeats seats;
    private final BookingRepository bookings;
    private final BookingTableRepository tables;
    private final TableWatchRepository watches;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    PartyTransactions(
            PartyRequestRepository parties, PartySeats seats, BookingRepository bookings, BookingTableRepository tables,
            TableWatchRepository watches, ApplicationEventPublisher events, Clock clock) {
        this.parties = parties;
        this.seats = seats;
        this.bookings = bookings;
        this.tables = tables;
        this.watches = watches;
        this.events = events;
        this.clock = clock;
    }

    @Transactional
    @CustomerScoped
    public PartyRequest insert(PartyRequest party) {
        parties.lockCustomer(party.customerId());
        if (parties.countOpen() >= PartyRule.MOST_OPEN) {
            throw new BookingRuleViolation(
                BookingRuleViolationReason.TOO_MANY_PARTIES,
                "a customer has " + PartyRule.MOST_OPEN + " party requests open at most");
        }
        try {
            parties.insert(party);
        } catch (DuplicateKeyException duplicate) {
            throw new ConflictException("you already asked this restaurant for that time", "BOOKING_ALREADY_BOOKED", Map.of());
        }
        events.publishEvent(PartyMoved.to(PartyStep.ASKED, party));
        return party;
    }

    @Transactional(readOnly = true)
    @CustomerScoped
    public Page<PartyRequest> list(PartyView view, PageRequest pageRequest) {
        return parties.list(view, pageRequest);
    }

    @Transactional(readOnly = true)
    @CustomerScoped
    public PartyRequest get(UUID partyId) {
        return parties.findById(partyId).orElseThrow(PartyTransactions::notFound);
    }

    @Transactional
    @CustomerScoped
    public PartyRequest cancel(UUID partyId) {
        var cancelled = locked(partyId).cancelled(clock.instant());
        parties.update(cancelled);
        events.publishEvent(PartyMoved.to(PartyStep.CANCELLED, cancelled));
        return cancelled;
    }

    @Transactional
    @CustomerScoped
    public PartyRequest accept(UUID partyId, UUID proposalId, BookableLocation location) {
        var party = locked(partyId);
        if (party.status() == PartyStatus.ACCEPTED) {
            return party;
        }
        var now = clock.instant();
        var proposal = party.requireProposal(proposalId, now);
        var held = seats.lockedFor(proposal, party.wish().partySize(), location);
        var booking = Booking.agreed(party, proposal, location.visit(), now);
        insert(booking, location);
        var accepted = party.accepted(booking.id(), now);
        parties.update(accepted);
        tables.hold(booking, held);
        watches.removeFor(location.id(), LocalDate.ofInstant(booking.startsAt(), location.zone()));
        events.publishEvent(PartyMoved.to(PartyStep.ACCEPTED, accepted));
        events.publishEvent(new BookingProgressed(booking.id()));
        return accepted;
    }

    private void insert(Booking booking, BookableLocation location) {
        try {
            bookings.insert(booking, BookingSlot.containing(booking.startsAt(), location.zone()).start());
        } catch (DuplicateKeyException duplicate) {
            throw BookingTransactions.alreadyBooked();
        }
    }

    private PartyRequest locked(UUID partyId) {
        return parties.findForUpdate(partyId).orElseThrow(PartyTransactions::notFound);
    }

    private static ResourceNotFoundException notFound() {
        return new ResourceNotFoundException("party request not found");
    }
}
