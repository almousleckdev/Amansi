package com.amansi.referrals.interfaces;

import java.time.Instant;
import java.util.UUID;

public record InvitationResponse(
    UUID id,
    String token,
    String link,
    String status,
    Instant createdAt,
    Instant expiresAt,
    int maxReferrals,
    long usedSlots,
    long remainingSlots) {
}
