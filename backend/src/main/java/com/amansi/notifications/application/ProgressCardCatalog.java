package com.amansi.notifications.application;

import com.amansi.notifications.domain.ProgressCard;
import com.amansi.notifications.domain.ProgressSubject;
import org.springframework.stereotype.Component;

import java.util.Optional;
import java.util.UUID;

@Component
class ProgressCardCatalog {

    private final OrderProgressCards orders;
    private final BookingProgressCards bookings;

    ProgressCardCatalog(OrderProgressCards orders, BookingProgressCards bookings) {
        this.orders = orders;
        this.bookings = bookings;
    }

    Optional<UUID> customerOf(ProgressSubject subject, UUID id) {
        return cardsOf(subject).customerOf(id);
    }

    Optional<ProgressCard> cardOf(ProgressSubject subject, UUID id, String language) {
        return cardsOf(subject).cardOf(id, language);
    }

    private ProgressCards cardsOf(ProgressSubject subject) {
        return switch (subject) {
            case ORDER -> orders;
            case BOOKING -> bookings;
        };
    }
}
