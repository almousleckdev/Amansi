package com.amansi.promotions.domain;

import com.amansi.platform.api.ConflictException;

import java.util.Map;

final class PlatformPause {

    private PlatformPause() {
    }

    static void requireMayResume(boolean pausedByPlatform, PromotionOwner by) {
        if (pausedByPlatform && by != PromotionOwner.PLATFORM) {
            throw new ConflictException("Naddina paused this, only Naddina can resume it", "OFFER_PAUSED_BY_PLATFORM", Map.of());
        }
    }
}
