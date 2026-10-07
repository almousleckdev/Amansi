package com.amansi.reviews.interfaces;

import com.amansi.reviews.domain.FeedbackAuthorType;
import com.amansi.reviews.domain.FeedbackKind;
import com.amansi.reviews.domain.FeedbackStatus;
import com.amansi.reviews.domain.FeedbackTopic;
import com.amansi.reviews.domain.PlatformFeedbackView;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record PlatformFeedbackResponse(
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

    static PlatformFeedbackResponse from(PlatformFeedbackView view) {
        return new PlatformFeedbackResponse(
            view.id(), view.authorType(), view.authorLabel(), view.kind(), view.topic(), view.rating(), view.message(),
            view.status(), view.createdAt(), view.resolvedAt(), view.resolutionNote());
    }
}
