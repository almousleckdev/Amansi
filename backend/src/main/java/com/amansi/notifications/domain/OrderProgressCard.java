package com.amansi.notifications.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record OrderProgressCard(
    UUID orderId, OrderProgressStage stage, String title, @Nullable String detail, Instant updatedAt) {

    public boolean isClosed() {
        return stage == OrderProgressStage.CLOSED;
    }
}
