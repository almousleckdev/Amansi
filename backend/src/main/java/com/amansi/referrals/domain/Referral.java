package com.amansi.referrals.domain;

import com.amansi.platform.api.ConflictException;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public final class Referral {

    private final UUID id;
    private final UUID invitationId;
    private final UUID inviterCustomerId;
    private final UUID referredCustomerId;
    private final Instant attachedAt;
    private ReferralStatus status;
    private @Nullable Instant registeredAt;
    private @Nullable UUID qualifyingOrderId;
    private @Nullable Instant qualifiedAt;
    private @Nullable Instant rewardedAt;
    private @Nullable String rejectionReason;
    private Instant updatedAt;

    private Referral(
            UUID id, UUID invitationId, UUID inviterCustomerId, UUID referredCustomerId, Instant attachedAt, ReferralStatus status,
            @Nullable Instant registeredAt, @Nullable UUID qualifyingOrderId, @Nullable Instant qualifiedAt,
            @Nullable Instant rewardedAt, @Nullable String rejectionReason, Instant updatedAt) {
        this.id = id;
        this.invitationId = invitationId;
        this.inviterCustomerId = inviterCustomerId;
        this.referredCustomerId = referredCustomerId;
        this.attachedAt = attachedAt;
        this.status = status;
        this.registeredAt = registeredAt;
        this.qualifyingOrderId = qualifyingOrderId;
        this.qualifiedAt = qualifiedAt;
        this.rewardedAt = rewardedAt;
        this.rejectionReason = rejectionReason;
        this.updatedAt = updatedAt;
    }

    public static Referral attach(ReferralInvitation invitation, UUID referredCustomerId, Instant now) {
        if (invitation.inviterCustomerId().equals(referredCustomerId)) {
            throw new IllegalArgumentException("a customer cannot be referred by themselves");
        }
        return new Referral(
            UUID.randomUUID(), invitation.id(), invitation.inviterCustomerId(), referredCustomerId, now, ReferralStatus.PENDING,
            null, null, null, null, null, now);
    }

    public static Referral restore(
            UUID id, UUID invitationId, UUID inviterCustomerId, UUID referredCustomerId, Instant attachedAt, ReferralStatus status,
            @Nullable Instant registeredAt, @Nullable UUID qualifyingOrderId, @Nullable Instant qualifiedAt,
            @Nullable Instant rewardedAt, @Nullable String rejectionReason, Instant updatedAt) {
        return new Referral(
            id, invitationId, inviterCustomerId, referredCustomerId, attachedAt, status, registeredAt, qualifyingOrderId,
            qualifiedAt, rewardedAt, rejectionReason, updatedAt);
    }

    public boolean markOrderInProgress(Instant now) {
        if (status == ReferralStatus.REGISTERED) {
            return false;
        }
        requireStatus("registered", ReferralStatus.PENDING);
        status = ReferralStatus.REGISTERED;
        registeredAt = now;
        updatedAt = now;
        return true;
    }

    public boolean markNoOrderInProgress(Instant now) {
        if (status == ReferralStatus.PENDING) {
            return false;
        }
        requireStatus("put back to pending", ReferralStatus.REGISTERED);
        status = ReferralStatus.PENDING;
        registeredAt = null;
        updatedAt = now;
        return true;
    }

    public void qualify(UUID orderId, Instant now) {
        requireStatus("qualified", ReferralStatus.PENDING, ReferralStatus.REGISTERED);
        status = ReferralStatus.QUALIFIED;
        qualifyingOrderId = orderId;
        qualifiedAt = now;
        updatedAt = now;
    }

    public void reward(Instant now) {
        requireStatus("rewarded", ReferralStatus.QUALIFIED);
        status = ReferralStatus.REWARDED;
        rewardedAt = now;
        updatedAt = now;
    }

    public void reject(String reason, Instant now) {
        requireStatus("rejected", ReferralStatus.PENDING, ReferralStatus.REGISTERED, ReferralStatus.QUALIFIED);
        status = ReferralStatus.REJECTED;
        rejectionReason = reason;
        updatedAt = now;
    }

    public void expire(Instant now) {
        requireStatus("expired", ReferralStatus.PENDING, ReferralStatus.REGISTERED);
        status = ReferralStatus.EXPIRED;
        updatedAt = now;
    }

    public boolean qualificationWindowEndedAt(Instant moment, ReferralSettings settings) {
        return !moment.isBefore(attachedAt.plus(settings.qualificationWindow()));
    }

    private void requireStatus(String action, ReferralStatus... allowed) {
        for (var candidate : allowed) {
            if (status == candidate) {
                return;
            }
        }
        throw new ConflictException("a referral that is " + status + " cannot be " + action);
    }

    public UUID id() {
        return id;
    }

    public UUID invitationId() {
        return invitationId;
    }

    public UUID inviterCustomerId() {
        return inviterCustomerId;
    }

    public UUID referredCustomerId() {
        return referredCustomerId;
    }

    public Instant attachedAt() {
        return attachedAt;
    }

    public ReferralStatus status() {
        return status;
    }

    public @Nullable Instant registeredAt() {
        return registeredAt;
    }

    public @Nullable UUID qualifyingOrderId() {
        return qualifyingOrderId;
    }

    public @Nullable Instant qualifiedAt() {
        return qualifiedAt;
    }

    public @Nullable Instant rewardedAt() {
        return rewardedAt;
    }

    public @Nullable String rejectionReason() {
        return rejectionReason;
    }

    public Instant updatedAt() {
        return updatedAt;
    }
}
