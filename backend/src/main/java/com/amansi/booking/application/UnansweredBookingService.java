package com.amansi.booking.application;

import com.amansi.booking.domain.UnansweredRequestRepository;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;

@Service
public class UnansweredBookingService {

    private final UnansweredRequestRepository requests;
    private final TransactionTemplate transaction;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public UnansweredBookingService(
            UnansweredRequestRepository requests, @Qualifier("adminTransactionTemplate") TransactionTemplate transaction,
            ApplicationEventPublisher events, Clock clock) {
        this.requests = requests;
        this.transaction = transaction;
        this.events = events;
        this.clock = clock;
    }

    public void followUp() {
        var now = clock.instant();
        transaction.executeWithoutResult(status -> {
            requests.closeDue(now).stream()
                .filter(request -> request.startsAt().isAfter(now))
                .forEach(request -> events.publishEvent(new BookingUnanswered(
                    request.customerId(), request.businessName(), request.locationName(), request.startsAt())));
            requests.claimReminders(now).forEach(request -> events.publishEvent(new BookingStillWaiting(
                request.businessId(), request.locationName(), request.startsAt(), request.partySize())));
        });
    }
}
