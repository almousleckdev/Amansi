package com.amansi.referrals.interfaces;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record ReferralEventResponse(String type, String actorType, @Nullable UUID actorId, @Nullable String detail, Instant createdAt) {
}
