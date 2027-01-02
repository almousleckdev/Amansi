package com.amansi.loyalty.application;

import com.amansi.loyalty.domain.CountedVisit;
import com.amansi.loyalty.domain.LoyaltyCard;
import com.amansi.loyalty.domain.LoyaltyGift;
import com.amansi.loyalty.domain.LoyaltyProgramme;
import com.amansi.loyalty.domain.LoyaltyStampRepository;
import com.amansi.loyalty.domain.StampedCard;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;
import java.time.LocalDate;
import java.util.Optional;
import java.util.UUID;

@NamedInterface
@Service
public class LoyaltyVisitService {

    private final LoyaltyStampRepository stamps;
    private final TransactionTemplate transaction;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    LoyaltyVisitService(
            LoyaltyStampRepository stamps, @Qualifier("adminTransactionTemplate") TransactionTemplate transaction,
            ApplicationEventPublisher events, Clock clock) {
        this.stamps = stamps;
        this.transaction = transaction;
        this.events = events;
        this.clock = clock;
    }

    public void record(CountedVisit visit) {
        transaction.executeWithoutResult(status -> stamps.programmeOf(visit.businessId())
            .filter(programme -> programme.counts(visit.paidMinorUnits()))
            .ifPresent(programme -> stamp(programme, visit)));
    }

    public void takeBack(UUID sourceId) {
        transaction.executeWithoutResult(status -> stamps.stampedBy(sourceId).ifPresent(found -> {
            stamps.lock(found.card().customerId(), found.card().businessId());
            stamps.stampedBy(sourceId).ifPresent(this::takeBack);
        }));
    }

    private void stamp(LoyaltyProgramme programme, CountedVisit visit) {
        stamps.lock(visit.customerId(), visit.businessId());
        var day = LocalDate.ofInstant(visit.finishedAt(), BookingLocationQueryService.operatingZone());
        if (stamps.isStamped(visit, day)) {
            return;
        }
        cardFor(programme, visit).ifPresent(card -> {
            stamps.stamp(card, visit, day);
            var stamped = card.stamped();
            if (stamped.isFull()) {
                var gift = LoyaltyGift.wonWith(stamped, visit);
                stamps.complete(stamped, gift, clock.instant());
                events.publishEvent(GiftWon.of(gift));
            }
        });
    }

    private Optional<LoyaltyCard> cardFor(LoyaltyProgramme programme, CountedVisit visit) {
        var open = stamps.openCardOf(visit.customerId(), visit.businessId());
        if (open.isPresent()) {
            return open.filter(card -> programme.fillsStartedCards(visit.finishedAt()));
        }
        if (!programme.active()) {
            return Optional.empty();
        }
        var started = LoyaltyCard.started(programme, visit);
        stamps.start(started, clock.instant());
        return Optional.of(started);
    }

    private void takeBack(StampedCard stamped) {
        var card = stamped.card();
        stamps.takeBack(stamped.stampId(), clock.instant());
        if (!stamped.completed()) {
            removeIfEmpty(card.withoutOneVisit());
            return;
        }
        var next = stamps.openCardOf(card.customerId(), card.businessId());
        if (next.isPresent()) {
            stamps.moveLatestStamp(next.get().id(), card.id());
            removeIfEmpty(next.get().withoutOneVisit());
        } else if (stamps.removeUnusedGift(card.id())) {
            stamps.reopen(card.id());
        }
    }

    private void removeIfEmpty(LoyaltyCard card) {
        if (card.visits() == 0) {
            stamps.remove(card.id());
        }
    }
}
