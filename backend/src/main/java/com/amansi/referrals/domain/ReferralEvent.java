package com.amansi.referrals.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record ReferralEvent(
    UUID id,
    @Nullable UUID invitationId,
    @Nullable UUID referralId,
    ReferralEventType type,
    EventActor actorType,
    @Nullable UUID actorId,
    @Nullable String detail,
    Instant createdAt) {

    public static ReferralEvent of(
            @Nullable UUID invitationId, @Nullable UUID referralId, ReferralEventType type, EventActor actorType,
            @Nullable UUID actorId, @Nullable String detail, Instant now) {
        return new ReferralEvent(UUID.randomUUID(), invitationId, referralId, type, actorType, actorId, detail, now);
    }
}
