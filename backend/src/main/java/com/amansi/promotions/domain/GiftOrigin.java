package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;

public record GiftOrigin(GiftReason reason, @Nullable String campaignTitle) {
}
