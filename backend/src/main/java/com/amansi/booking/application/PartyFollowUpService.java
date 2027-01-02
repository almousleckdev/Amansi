package com.amansi.booking.application;

import com.amansi.booking.domain.PartyFollowUpRepository;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;

@Service
public class PartyFollowUpService {

    private final PartyFollowUpRepository parties;
    private final TransactionTemplate transaction;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    PartyFollowUpService(
            PartyFollowUpRepository parties, @Qualifier("adminTransactionTemplate") TransactionTemplate transaction,
            ApplicationEventPublisher events, Clock clock) {
        this.parties = parties;
        this.transaction = transaction;
        this.events = events;
        this.clock = clock;
    }

    public void followUp() {
        var now = clock.instant();
        transaction.executeWithoutResult(status -> {
            parties.closeDue(now).stream()
                .filter(party -> !party.answered())
                .forEach(party -> events.publishEvent(PartyMoved.to(PartyStep.UNANSWERED, party)));
            parties.claimReminders(now).forEach(
                party -> events.publishEvent(PartyMoved.to(PartyStep.STILL_WAITING, party)));
        });
    }
}
