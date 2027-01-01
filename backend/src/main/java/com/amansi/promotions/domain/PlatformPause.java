package com.amansi.promotions.domain;

import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.DomainException;
import org.jspecify.annotations.Nullable;

import java.util.Map;

final class PlatformPause {

    private PlatformPause() {
    }

    static void requireReason(PromotionOwner owner, PromotionOwner by, @Nullable String reason) {
        if (owner == PromotionOwner.VENDOR && by == PromotionOwner.PLATFORM && (reason == null || reason.isBlank())) {
            throw new DomainException("give the restaurant a reason for pausing its offer", "PAUSE_REASON_REQUIRED");
        }
    }

    static void requireMayResume(boolean pausedByPlatform, PromotionOwner by) {
        if (pausedByPlatform && by != PromotionOwner.PLATFORM) {
            throw new ConflictException("Naddina paused this, only Naddina can resume it", "OFFER_PAUSED_BY_PLATFORM", Map.of());
        }
    }
}
