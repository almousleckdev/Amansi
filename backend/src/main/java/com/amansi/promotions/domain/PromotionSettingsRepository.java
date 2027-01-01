package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public interface PromotionSettingsRepository {

    @Nullable Long lowPriceLimit();

    void changeLowPriceLimit(@Nullable Long limit, UUID adminId, Instant now);
}
