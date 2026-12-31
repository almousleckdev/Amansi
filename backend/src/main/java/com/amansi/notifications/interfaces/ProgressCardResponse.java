package com.amansi.notifications.interfaces;

import com.amansi.notifications.domain.ProgressCard;
import com.amansi.notifications.domain.ProgressSubject;
import com.fasterxml.jackson.annotation.JsonInclude;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record ProgressCardResponse(
    @JsonInclude(JsonInclude.Include.NON_NULL) @Nullable UUID orderId,
    @JsonInclude(JsonInclude.Include.NON_NULL) @Nullable UUID bookingId,
    String stage, int percent, String headline, @Nullable String detail,
    @Nullable Long countdownTo, @Nullable Long shownUntil, long updatedAt) {

    static ProgressCardResponse from(ProgressCard card) {
        return new ProgressCardResponse(
            card.subject() == ProgressSubject.ORDER ? card.id() : null,
            card.subject() == ProgressSubject.BOOKING ? card.id() : null,
            card.stage().name(), card.stage().percent(), card.title(), card.detail(),
            millisOf(card.countdownTo()), millisOf(card.shownUntil()),
            card.updatedAt().toEpochMilli());
    }

    private static @Nullable Long millisOf(@Nullable Instant moment) {
        return moment == null ? null : moment.toEpochMilli();
    }
}
