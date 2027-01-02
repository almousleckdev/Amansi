package com.amansi.booking.application;

import com.amansi.booking.domain.Booking;
import com.amansi.booking.domain.BookingExtra;
import com.amansi.booking.domain.BookingRuleViolation;
import com.amansi.booking.domain.BookingRuleViolationReason;
import com.amansi.booking.domain.ExtraOffer;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;

@Component
class ExtraChoice {

    private final ExtraOfferService offers;
    private final Clock clock;

    ExtraChoice(ExtraOfferService offers, Clock clock) {
        this.offers = offers;
        this.clock = clock;
    }

    List<BookingExtra> of(UUID locationId, LocalDate day, List<UUID> wanted) {
        return choose(locationId, day, wanted, List.of(), true);
    }

    List<BookingExtra> changedTo(Booking booking, LocalDate day, @Nullable List<UUID> wanted) {
        var before = booking.extras();
        var bookedFor = LocalDate.ofInstant(booking.startsAt(), BookingLocationQueryService.operatingZone());
        return choose(
            booking.locationId(), day, wanted == null ? before.stream().map(BookingExtra::extraId).toList() : wanted, before,
            day.isBefore(bookedFor));
    }

    private List<BookingExtra> choose(
            UUID locationId, LocalDate day, List<UUID> wanted, List<BookingExtra> before, boolean sooner) {
        if (wanted.isEmpty()) {
            return List.of();
        }
        var offered = offers.shownToCustomers(locationId).stream()
            .collect(Collectors.toMap(ExtraOffer::id, Function.identity()));
        var kept = before.stream().collect(Collectors.toMap(BookingExtra::extraId, Function.identity()));
        return wanted.stream().distinct().map(id -> chosen(offered.get(id), kept.get(id), day, sooner)).toList();
    }

    private BookingExtra chosen(@Nullable ExtraOffer offer, @Nullable BookingExtra kept, LocalDate day, boolean sooner) {
        if (offer == null) {
            if (kept == null) {
                throw new BookingRuleViolation(BookingRuleViolationReason.UNKNOWN_EXTRA, "this extra is no longer offered");
            }
            return kept;
        }
        var today = LocalDate.ofInstant(clock.instant(), BookingLocationQueryService.operatingZone());
        if ((kept == null || sooner) && !offer.canStillBeAskedFor(day, today)) {
            throw new BookingRuleViolation(
                BookingRuleViolationReason.EXTRA_TOO_LATE, offer.name() + " is asked for " + offer.daysAhead() + " days ahead");
        }
        return kept == null ? offer.chosen() : kept;
    }
}
