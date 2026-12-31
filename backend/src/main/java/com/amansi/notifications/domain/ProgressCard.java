package com.amansi.notifications.domain;

import org.jspecify.annotations.Nullable;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

public record ProgressCard(
    ProgressSubject subject, UUID id, ProgressStage stage, String title, @Nullable String detail,
    @Nullable Instant countdownTo, @Nullable Instant shownUntil, Instant updatedAt) {

    private static final Duration FRESH_FOR = Duration.ofHours(1);

    public boolean isClosed() {
        return stage.isClosed();
    }

    public Instant freshUntil() {
        return shownUntil == null || isClosed() ? updatedAt.plus(FRESH_FOR) : shownUntil;
    }
}
