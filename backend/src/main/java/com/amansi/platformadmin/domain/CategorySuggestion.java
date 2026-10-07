package com.amansi.platformadmin.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public class CategorySuggestion {

    private final UUID id;
    private final CategorySuggestionKind kind;
    private final String suggestedName;
    private final UUID businessId;
    private CategorySuggestionStatus status;
    private @Nullable UUID resultingCategoryId;
    private @Nullable String reviewNote;
    private final Instant createdAt;
    private @Nullable Instant reviewedAt;

    private CategorySuggestion(
            UUID id, CategorySuggestionKind kind, String suggestedName, UUID businessId, CategorySuggestionStatus status,
            @Nullable UUID resultingCategoryId, @Nullable String reviewNote, Instant createdAt,
            @Nullable Instant reviewedAt) {
        this.id = id;
        this.kind = kind;
        this.suggestedName = suggestedName;
        this.businessId = businessId;
        this.status = status;
        this.resultingCategoryId = resultingCategoryId;
        this.reviewNote = reviewNote;
        this.createdAt = createdAt;
        this.reviewedAt = reviewedAt;
    }

    public static CategorySuggestion submit(CategorySuggestionKind kind, String suggestedName, UUID businessId, Instant now) {
        if (suggestedName == null || suggestedName.isBlank()) {
            throw new IllegalArgumentException("suggested category name must not be blank");
        }
        return new CategorySuggestion(
            UUID.randomUUID(), kind, suggestedName.trim(), businessId, CategorySuggestionStatus.PENDING,
            null, null, now, null);
    }

    public static CategorySuggestion reconstitute(
            UUID id, CategorySuggestionKind kind, String suggestedName, UUID businessId, CategorySuggestionStatus status,
            @Nullable UUID resultingCategoryId, @Nullable String reviewNote, Instant createdAt,
            @Nullable Instant reviewedAt) {
        return new CategorySuggestion(
            id, kind, suggestedName, businessId, status, resultingCategoryId, reviewNote, createdAt, reviewedAt);
    }

    public void approve(UUID newCategoryId, Instant now) {
        requirePending();
        status = CategorySuggestionStatus.APPROVED;
        resultingCategoryId = newCategoryId;
        reviewedAt = now;
    }

    public void mergeInto(UUID existingCategoryId, Instant now) {
        requirePending();
        status = CategorySuggestionStatus.MERGED;
        resultingCategoryId = existingCategoryId;
        reviewedAt = now;
    }

    public void reject(@Nullable String note, Instant now) {
        requirePending();
        status = CategorySuggestionStatus.REJECTED;
        reviewNote = note;
        reviewedAt = now;
    }

    private void requirePending() {
        if (status != CategorySuggestionStatus.PENDING) {
            throw new IllegalStateException("category suggestion already reviewed: " + status);
        }
    }

    public UUID id() { return id; }
    public CategorySuggestionKind kind() { return kind; }
    public String suggestedName() { return suggestedName; }
    public UUID businessId() { return businessId; }
    public CategorySuggestionStatus status() { return status; }
    public @Nullable UUID resultingCategoryId() { return resultingCategoryId; }
    public @Nullable String reviewNote() { return reviewNote; }
    public Instant createdAt() { return createdAt; }
    public @Nullable Instant reviewedAt() { return reviewedAt; }
}
