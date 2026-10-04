package com.amansi.reviews.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record PublicReview(UUID id, String reviewerName, int rating, @Nullable String comment, Instant createdAt) {
}
