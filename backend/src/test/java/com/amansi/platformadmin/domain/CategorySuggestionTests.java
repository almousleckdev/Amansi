package com.amansi.platformadmin.domain;

import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class CategorySuggestionTests {

    private static final Instant NOW = Instant.parse("2026-09-24T10:00:00Z");

    private CategorySuggestion pending() {
        return CategorySuggestion.submit(CategorySuggestionKind.BUSINESS, "  Ethiopian  ", UUID.randomUUID(), NOW);
    }

    @Test
    void aNewSuggestionIsPendingAndTrimmed() {
        var suggestion = pending();

        assertThat(suggestion.status()).isEqualTo(CategorySuggestionStatus.PENDING);
        assertThat(suggestion.suggestedName()).isEqualTo("Ethiopian");
    }

    @Test
    void aBlankSuggestionIsRejected() {
        assertThatThrownBy(() -> CategorySuggestion.submit(CategorySuggestionKind.BUSINESS, " ", UUID.randomUUID(), NOW))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void approvingRecordsTheResultingCategory() {
        var suggestion = pending();
        var categoryId = UUID.randomUUID();

        suggestion.approve(categoryId, NOW);

        assertThat(suggestion.status()).isEqualTo(CategorySuggestionStatus.APPROVED);
        assertThat(suggestion.resultingCategoryId()).isEqualTo(categoryId);
    }

    @Test
    void mergingRecordsTheExistingCategory() {
        var suggestion = pending();
        var existingId = UUID.randomUUID();

        suggestion.mergeInto(existingId, NOW);

        assertThat(suggestion.status()).isEqualTo(CategorySuggestionStatus.MERGED);
        assertThat(suggestion.resultingCategoryId()).isEqualTo(existingId);
    }

    @Test
    void rejectingKeepsTheReviewNote() {
        var suggestion = pending();

        suggestion.reject("duplicate of African Food", NOW);

        assertThat(suggestion.status()).isEqualTo(CategorySuggestionStatus.REJECTED);
        assertThat(suggestion.reviewNote()).isEqualTo("duplicate of African Food");
    }

    @Test
    void aReviewedSuggestionCannotBeReviewedAgain() {
        var suggestion = pending();
        suggestion.reject(null, NOW);

        assertThatThrownBy(() -> suggestion.approve(UUID.randomUUID(), NOW)).isInstanceOf(IllegalStateException.class);
        assertThatThrownBy(() -> suggestion.mergeInto(UUID.randomUUID(), NOW)).isInstanceOf(IllegalStateException.class);
        assertThatThrownBy(() -> suggestion.reject(null, NOW)).isInstanceOf(IllegalStateException.class);
    }
}
