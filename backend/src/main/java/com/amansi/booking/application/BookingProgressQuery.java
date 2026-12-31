package com.amansi.booking.application;

import com.amansi.booking.domain.BookingProgressPhase;
import com.amansi.booking.domain.BookingProgressReader;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@NamedInterface
@Service
public class BookingProgressQuery {

    private final BookingProgressReader reader;
    private final Clock clock;

    BookingProgressQuery(BookingProgressReader reader, Clock clock) {
        this.reader = reader;
        this.clock = clock;
    }

    public Optional<BookingProgressView> find(UUID bookingId) {
        return reader.find(bookingId).map(facts -> new BookingProgressView(
            facts.customerId(), facts.businessName(), facts.startsAt(), facts.partySize(), facts.phaseAt(clock.instant())));
    }

    public List<UUID> currentOf(UUID customerId) {
        var now = clock.instant();
        return reader.acceptedOf(
            customerId, now.minus(BookingProgressPhase.SHOWN_AFTER), now.plus(BookingProgressPhase.SHOWN_BEFORE));
    }
}
