package com.amansi.reviews.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record PlatformFeedback(
    UUID id,
    FeedbackAuthorType authorType,
    UUID authorId,
    @Nullable UUID businessId,
    @Nullable String authorLabel,
    FeedbackKind kind,
    FeedbackTopic topic,
    @Nullable Integer rating,
    @Nullable String message,
    FeedbackStatus status,
    Instant createdAt) {

    public static final int MAX_MESSAGE_LENGTH = 1000;

    public static PlatformFeedback submit(
            FeedbackAuthorType authorType, UUID authorId, @Nullable UUID businessId, @Nullable String authorLabel,
            FeedbackKind kind, FeedbackTopic topic, @Nullable Integer rating, @Nullable String message, Instant now) {
        var text = message == null || message.isBlank() ? null : message.trim();
        if (text != null && text.length() > MAX_MESSAGE_LENGTH) {
            throw new IllegalArgumentException("the message must be at most " + MAX_MESSAGE_LENGTH + " characters");
        }
        if (kind == FeedbackKind.REVIEW) {
            if (rating == null || rating < 1 || rating > 5) {
                throw new IllegalArgumentException("a review needs a rating between 1 and 5");
            }
        } else {
            if (rating != null) {
                throw new IllegalArgumentException("only a review carries a rating");
            }
            if (text == null) {
                throw new IllegalArgumentException("describe the issue or the improvement");
            }
        }
        if ((authorType == FeedbackAuthorType.VENDOR) != (businessId != null)) {
            throw new IllegalArgumentException("a restaurant's feedback is tied to its business, and nobody else's is");
        }
        return new PlatformFeedback(
            UUID.randomUUID(), authorType, authorId, businessId, authorLabel, kind, topic, rating, text, FeedbackStatus.OPEN, now);
    }
}
