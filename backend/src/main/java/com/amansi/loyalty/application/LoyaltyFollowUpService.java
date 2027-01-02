package com.amansi.loyalty.application;

import com.amansi.loyalty.domain.LoyaltySystemRepository;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;

@Service
public class LoyaltyFollowUpService {

    private final LoyaltySystemRepository loyalty;
    private final TransactionTemplate transaction;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    LoyaltyFollowUpService(
            LoyaltySystemRepository loyalty, @Qualifier("adminTransactionTemplate") TransactionTemplate transaction,
            ApplicationEventPublisher events, Clock clock) {
        this.loyalty = loyalty;
        this.transaction = transaction;
        this.events = events;
        this.clock = clock;
    }

    public void followUp() {
        var now = clock.instant();
        transaction.executeWithoutResult(status -> {
            loyalty.claimReminders(now).forEach(gift -> events.publishEvent(GiftEndsSoon.of(gift)));
            loyalty.removeAbandonedCards(now);
        });
    }
}
