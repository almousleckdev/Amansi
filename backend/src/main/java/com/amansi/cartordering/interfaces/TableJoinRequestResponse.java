package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.TableJoinRequest;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record TableJoinRequestResponse(UUID id, String status, Instant expiresAt, @Nullable UUID visitId) {

    static TableJoinRequestResponse from(TableJoinRequest request) {
        return new TableJoinRequestResponse(
            request.id(), request.status().name(), request.expiresAt(),
            request.hasAnswer(true) ? request.visitId() : null);
    }
}
