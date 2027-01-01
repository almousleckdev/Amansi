package com.amansi.storefront.application;

import com.amansi.addressesgeo.application.AddressQueryService;
import com.amansi.addressesgeo.application.CustomerPlace;
import com.amansi.customeridentity.application.CustomerProfileService;
import com.amansi.customeridentity.application.CustomerStanding;
import com.amansi.storefront.domain.NewsHours;
import com.amansi.storefront.domain.NewsRepository;
import com.amansi.storefront.domain.NewsRoundRepository;
import com.amansi.storefront.domain.SentNews;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;
import java.time.Instant;
import java.util.List;
import java.util.Objects;

@Service
public class NewsService {

    private static final Logger LOG = LoggerFactory.getLogger(NewsService.class);
    private static final int BATCH = 100;

    private final NewsFinder finder;
    private final NewsRepository news;
    private final NewsRoundRepository rounds;
    private final AddressQueryService addresses;
    private final CustomerProfileService customers;
    private final TransactionTemplate transaction;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    NewsService(
            NewsFinder finder, NewsRepository news, NewsRoundRepository rounds, AddressQueryService addresses,
            CustomerProfileService customers, TransactionTemplate transaction, ApplicationEventPublisher events, Clock clock) {
        this.finder = finder;
        this.news = news;
        this.rounds = rounds;
        this.addresses = addresses;
        this.customers = customers;
        this.transaction = transaction;
        this.events = events;
        this.clock = clock;
    }

    public void tellCustomers() {
        var now = clock.instant();
        if (!NewsHours.include(now, BookingLocationQueryService.operatingZone())) {
            return;
        }
        for (var place : Objects.requireNonNull(transaction.execute(status -> nextPlaces(now)))) {
            try {
                tell(place, now);
            } catch (RuntimeException exception) {
                LOG.warn("looking for restaurant news for a customer failed", exception);
            }
        }
    }

    private List<CustomerPlace> nextPlaces(Instant now) {
        var saved = rounds.lockUnlessTaken().filter(round -> !round.isResting(now));
        if (saved.isEmpty()) {
            return List.of();
        }
        var round = saved.get().currentAt(now);
        var places = addresses.defaultPlacesAfter(round.lastCustomerId(), BATCH);
        var reached = places.isEmpty() ? round : round.reached(places.getLast().customerId());
        rounds.save(places.size() < BATCH ? reached.finish() : reached);
        return places;
    }

    private void tell(CustomerPlace place, Instant now) {
        var customerId = place.customerId();
        if (news.isSwitchedOff(customerId) || customers.standingOf(customerId).filter(CustomerStanding::active).isEmpty()) {
            return;
        }
        finder.find(customerId, place.pin(), news.historyOf(customerId), now, BookingLocationQueryService.operatingZone())
            .ifPresent(found -> transaction.executeWithoutResult(status -> {
                news.record(customerId, new SentNews(found.kind(), found.subjectId(), now));
                events.publishEvent(found.to(customerId));
            }));
    }
}
