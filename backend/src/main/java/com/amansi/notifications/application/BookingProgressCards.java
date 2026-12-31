package com.amansi.notifications.application;

import com.amansi.booking.application.BookingProgressQuery;
import com.amansi.booking.application.BookingProgressView;
import com.amansi.booking.domain.BookingProgressPhase;
import com.amansi.notifications.domain.BookingProgressStage;
import com.amansi.notifications.domain.ProgressCard;
import com.amansi.notifications.domain.ProgressSubject;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

@Component
class BookingProgressCards implements ProgressCards {

    private final BookingProgressQuery bookings;
    private final BookingProgressTexts texts;
    private final Clock clock;

    BookingProgressCards(BookingProgressQuery bookings, BookingProgressTexts texts, Clock clock) {
        this.bookings = bookings;
        this.texts = texts;
        this.clock = clock;
    }

    @Override
    public Optional<UUID> customerOf(UUID bookingId) {
        return bookings.find(bookingId).map(BookingProgressView::customerId);
    }

    @Override
    public Optional<ProgressCard> cardOf(UUID bookingId, String language) {
        var readAt = clock.instant();
        return bookings.find(bookingId).map(booking -> {
            var stage = stageOf(booking.phase());
            return new ProgressCard(
                ProgressSubject.BOOKING, bookingId, stage, texts.titleOf(stage, booking, language),
                texts.detailOf(stage, booking, language), countdownOf(stage, booking), booking.shownUntil(), readAt);
        });
    }

    private static @Nullable Instant countdownOf(BookingProgressStage stage, BookingProgressView booking) {
        return stage == BookingProgressStage.TABLE_SOON || stage == BookingProgressStage.TIME_TO_LEAVE
            ? booking.startsAt() : null;
    }

    private static BookingProgressStage stageOf(BookingProgressPhase phase) {
        return switch (phase) {
            case TABLE_SOON -> BookingProgressStage.TABLE_SOON;
            case TIME_TO_LEAVE -> BookingProgressStage.TIME_TO_LEAVE;
            case TABLE_READY -> BookingProgressStage.TABLE_READY;
            case CLOSED -> BookingProgressStage.CLOSED;
        };
    }
}
