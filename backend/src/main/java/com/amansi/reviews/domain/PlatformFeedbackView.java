package com.amansi.reviews.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record PlatformFeedbackView(
    UUID id,
    FeedbackAuthorType authorType,
    String authorLabel,
    FeedbackKind kind,
    FeedbackTopic topic,
    @Nullable Integer rating,
    @Nullable String message,
    FeedbackStatus status,
    Instant createdAt,
    @Nullable Instant resolvedAt,
    @Nullable String resolutionNote) {
}
