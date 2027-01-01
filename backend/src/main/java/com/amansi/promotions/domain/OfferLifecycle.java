package com.amansi.promotions.domain;

import com.amansi.platform.api.ConflictException;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

public final class OfferLifecycle {

    private static final Set<OfferStatus> EDITABLE = Set.of(OfferStatus.DRAFT, OfferStatus.PAUSED, OfferStatus.REJECTED);

    private OfferStatus status;
    private @Nullable UUID approvedBy;
    private @Nullable Instant approvedAt;
    private @Nullable String rejectionReason;
    private boolean pausedByPlatform;
    private @Nullable String pauseReason;

    private OfferLifecycle(
            OfferStatus status, @Nullable UUID approvedBy, @Nullable Instant approvedAt, @Nullable String rejectionReason,
            boolean pausedByPlatform, @Nullable String pauseReason) {
        this.status = status;
        this.approvedBy = approvedBy;
        this.approvedAt = approvedAt;
        this.rejectionReason = rejectionReason;
        this.pausedByPlatform = pausedByPlatform;
        this.pauseReason = pauseReason;
    }

    public static OfferLifecycle draft() {
        return new OfferLifecycle(OfferStatus.DRAFT, null, null, null, false, null);
    }

    public static OfferLifecycle restore(
            OfferStatus status, @Nullable UUID approvedBy, @Nullable Instant approvedAt, @Nullable String rejectionReason,
            boolean pausedByPlatform, @Nullable String pauseReason) {
        return new OfferLifecycle(
            status == OfferStatus.PENDING_APPROVAL ? OfferStatus.DRAFT : status, approvedBy, approvedAt, rejectionReason, pausedByPlatform, pauseReason);
    }

    public OfferStatus status() {
        return status;
    }

    public @Nullable UUID approvedBy() {
        return approvedBy;
    }

    public @Nullable Instant approvedAt() {
        return approvedAt;
    }

    public @Nullable String rejectionReason() {
        return rejectionReason;
    }

    public boolean isPausedByPlatform() {
        return pausedByPlatform;
    }

    public @Nullable String pauseReason() {
        return pauseReason;
    }

    public boolean isEditable() {
        return EDITABLE.contains(status);
    }

    public boolean isLive() {
        return status == OfferStatus.ACTIVE;
    }

    public void requireEditable() {
        if (!isEditable()) {
            throw invalid("an offer can only be changed while it is a draft, paused or refused");
        }
    }

    public void submit() {
        requireStatus("published", OfferStatus.DRAFT, OfferStatus.REJECTED);
        status = OfferStatus.ACTIVE;
        rejectionReason = null;
    }

    public void activate(UUID adminId, Instant now) {
        requireStatus("activated", OfferStatus.DRAFT);
        status = OfferStatus.ACTIVE;
        approvedBy = adminId;
        approvedAt = now;
    }

    public void pause(PromotionOwner by, @Nullable String reason) {
        requireStatus("paused", OfferStatus.ACTIVE);
        status = OfferStatus.PAUSED;
        pausedByPlatform = by == PromotionOwner.PLATFORM;
        pauseReason = reason == null || reason.isBlank() ? null : reason.trim();
    }

    public void resume(PromotionOwner by) {
        requireStatus("resumed", OfferStatus.PAUSED);
        PlatformPause.requireMayResume(pausedByPlatform, by);
        status = OfferStatus.ACTIVE;
        pausedByPlatform = false;
        pauseReason = null;
    }

    public void end() {
        if (status == OfferStatus.ENDED) {
            throw invalid("this offer already ended");
        }
        status = OfferStatus.ENDED;
        pausedByPlatform = false;
        pauseReason = null;
    }

    private void requireStatus(String action, OfferStatus... allowed) {
        for (var candidate : allowed) {
            if (status == candidate) {
                return;
            }
        }
        throw invalid("an offer that is " + status.name().toLowerCase().replace('_', ' ') + " cannot be " + action);
    }

    private static ConflictException invalid(String message) {
        return new ConflictException(message, "OFFER_STATE_INVALID", Map.of());
    }
}
