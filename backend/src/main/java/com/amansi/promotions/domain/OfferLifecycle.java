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

    private OfferLifecycle(
            OfferStatus status, @Nullable UUID approvedBy, @Nullable Instant approvedAt, @Nullable String rejectionReason,
            boolean pausedByPlatform) {
        this.status = status;
        this.approvedBy = approvedBy;
        this.approvedAt = approvedAt;
        this.rejectionReason = rejectionReason;
        this.pausedByPlatform = pausedByPlatform;
    }

    public static OfferLifecycle draft() {
        return new OfferLifecycle(OfferStatus.DRAFT, null, null, null, false);
    }

    public static OfferLifecycle restore(
            OfferStatus status, @Nullable UUID approvedBy, @Nullable Instant approvedAt, @Nullable String rejectionReason,
            boolean pausedByPlatform) {
        return new OfferLifecycle(status, approvedBy, approvedAt, rejectionReason, pausedByPlatform);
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

    public void submit(boolean needsApproval) {
        requireStatus("submitted", OfferStatus.DRAFT, OfferStatus.REJECTED);
        status = needsApproval ? OfferStatus.PENDING_APPROVAL : OfferStatus.ACTIVE;
        rejectionReason = null;
    }

    public void activate(UUID adminId, Instant now) {
        requireStatus("activated", OfferStatus.DRAFT);
        status = OfferStatus.ACTIVE;
        approvedBy = adminId;
        approvedAt = now;
    }

    public void approve(UUID adminId, Instant now) {
        requireStatus("approved", OfferStatus.PENDING_APPROVAL);
        status = OfferStatus.ACTIVE;
        approvedBy = adminId;
        approvedAt = now;
        rejectionReason = null;
    }

    public void reject(String reason) {
        requireStatus("refused", OfferStatus.PENDING_APPROVAL);
        if (reason.isBlank()) {
            throw new IllegalArgumentException("a reason is required to refuse an offer");
        }
        status = OfferStatus.REJECTED;
        rejectionReason = reason.trim();
    }

    public void withdrawApproval() {
        approvedBy = null;
        approvedAt = null;
    }

    public void pause(PromotionOwner by) {
        requireStatus("paused", OfferStatus.ACTIVE);
        status = OfferStatus.PAUSED;
        pausedByPlatform = by == PromotionOwner.PLATFORM;
    }

    public void resume(PromotionOwner by, boolean needsApproval) {
        requireStatus("resumed", OfferStatus.PAUSED);
        if (pausedByPlatform && by != PromotionOwner.PLATFORM) {
            throw new ConflictException("Naddina paused this offer, only Naddina can resume it", "OFFER_PAUSED_BY_PLATFORM", Map.of());
        }
        status = needsApproval && approvedBy == null ? OfferStatus.PENDING_APPROVAL : OfferStatus.ACTIVE;
        pausedByPlatform = false;
    }

    public void end() {
        if (status == OfferStatus.ENDED) {
            throw invalid("this offer already ended");
        }
        status = OfferStatus.ENDED;
        pausedByPlatform = false;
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
