package com.amansi.referrals.domain;

import com.amansi.platform.api.ConflictException;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public final class ReferralInvitation {

    private final UUID id;
    private final UUID inviterCustomerId;
    private final int maxReferrals;
    private final Instant createdAt;
    private final Instant expiresAt;
    private InvitationStatus status;
    private @Nullable Instant revokedAt;
    private @Nullable UUID revokedBy;
    private @Nullable String revokedReason;

    private ReferralInvitation(
            UUID id, UUID inviterCustomerId, int maxReferrals, Instant createdAt, Instant expiresAt, InvitationStatus status,
            @Nullable Instant revokedAt, @Nullable UUID revokedBy, @Nullable String revokedReason) {
        this.id = id;
        this.inviterCustomerId = inviterCustomerId;
        this.maxReferrals = maxReferrals;
        this.createdAt = createdAt;
        this.expiresAt = expiresAt;
        this.status = status;
        this.revokedAt = revokedAt;
        this.revokedBy = revokedBy;
        this.revokedReason = revokedReason;
    }

    public static ReferralInvitation create(UUID inviterCustomerId, ReferralSettings settings, Instant now) {
        return new ReferralInvitation(
            UUID.randomUUID(), inviterCustomerId, settings.maxReferralsPerInvitation(), now,
            now.plus(settings.invitationValidity()), InvitationStatus.ACTIVE, null, null, null);
    }

    public static ReferralInvitation restore(
            UUID id, UUID inviterCustomerId, int maxReferrals, Instant createdAt, Instant expiresAt, InvitationStatus status,
            @Nullable Instant revokedAt, @Nullable UUID revokedBy, @Nullable String revokedReason) {
        return new ReferralInvitation(
            id, inviterCustomerId, maxReferrals, createdAt, expiresAt, status, revokedAt, revokedBy, revokedReason);
    }

    public boolean hasExpiredAt(Instant moment) {
        return !moment.isBefore(expiresAt);
    }

    public boolean isUsableAt(Instant moment) {
        return status == InvitationStatus.ACTIVE && !hasExpiredAt(moment);
    }

    public boolean expire() {
        if (status != InvitationStatus.ACTIVE) {
            return false;
        }
        status = InvitationStatus.EXPIRED;
        return true;
    }

    public void exhaust() {
        if (status != InvitationStatus.ACTIVE) {
            throw new ConflictException("only an active invitation can be exhausted");
        }
        status = InvitationStatus.EXHAUSTED;
    }

    public void revoke(UUID adminId, String reason, Instant now) {
        if (status != InvitationStatus.ACTIVE && status != InvitationStatus.EXHAUSTED) {
            throw new ConflictException("only an active or used-up invitation can be revoked");
        }
        status = InvitationStatus.REVOKED;
        revokedAt = now;
        revokedBy = adminId;
        revokedReason = reason;
    }

    public UUID id() {
        return id;
    }

    public UUID inviterCustomerId() {
        return inviterCustomerId;
    }

    public int maxReferrals() {
        return maxReferrals;
    }

    public Instant createdAt() {
        return createdAt;
    }

    public Instant expiresAt() {
        return expiresAt;
    }

    public InvitationStatus status() {
        return status;
    }

    public @Nullable Instant revokedAt() {
        return revokedAt;
    }

    public @Nullable UUID revokedBy() {
        return revokedBy;
    }

    public @Nullable String revokedReason() {
        return revokedReason;
    }
}
