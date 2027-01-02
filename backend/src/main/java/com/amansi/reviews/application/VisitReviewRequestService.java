package com.amansi.reviews.application;

import com.amansi.booking.application.ReminderPreferenceQuery;
import com.amansi.reviews.domain.RestaurantVisit;
import com.amansi.reviews.domain.RestaurantVisitRepository;
import com.amansi.reviews.domain.ReviewRequestHours;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;
import java.time.Duration;
import java.util.List;

@Service
public class VisitReviewRequestService {

    private static final Duration ASKED_AFTER = Duration.ofHours(1);
    private static final Duration REMINDED_AFTER = Duration.ofDays(2);

    private final RestaurantVisitRepository visits;
    private final ReminderPreferenceQuery preferences;
    private final TransactionTemplate transaction;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public VisitReviewRequestService(
            RestaurantVisitRepository visits, ReminderPreferenceQuery preferences,
            @Qualifier("adminTransactionTemplate") TransactionTemplate transaction, ApplicationEventPublisher events,
            Clock clock) {
        this.visits = visits;
        this.preferences = preferences;
        this.transaction = transaction;
        this.events = events;
        this.clock = clock;
    }

    public void ask() {
        var now = clock.instant();
        if (!ReviewRequestHours.allow(now.atZone(BookingLocationQueryService.operatingZone()).toLocalTime())) {
            return;
        }
        transaction.executeWithoutResult(status -> {
            send(visits.claimReminders(now.minus(REMINDED_AFTER), now));
            send(visits.claimRequests(now.minus(ASKED_AFTER), now));
        });
    }

    private void send(List<RestaurantVisit> claimed) {
        var silent = preferences.switchedOffAmong(claimed.stream().map(RestaurantVisit::customerId).toList());
        claimed.stream().filter(visit -> !silent.contains(visit.customerId()))
            .forEach(visit -> events.publishEvent(
                new VisitReviewAsked(visit.customerId(), visit.id(), visit.businessName())));
    }
}
