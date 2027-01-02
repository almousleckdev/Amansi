package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.TableCall;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record TableCallResponse(
    UUID id, String reason, Instant calledAt, @Nullable Instant answeredAt, @Nullable Instant nextCallAt) {

    static @Nullable TableCallResponse from(@Nullable TableCall call) {
        return call == null ? null : new TableCallResponse(
            call.id(), call.reason().name(), call.calledAt(), call.answeredAt(), call.isOpen() ? null : call.nextCallAt());
    }
}
