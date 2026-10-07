package com.amansi.platformadmin.application;

import com.amansi.platformadmin.domain.CategorySuggestion;
import com.amansi.platformadmin.domain.CategorySuggestionKind;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.UUID;

@NamedInterface
public record CategoryRequestView(
    UUID id, CategorySuggestionKind kind, String name, String status, @Nullable String reviewNote, Instant createdAt) {

    static CategoryRequestView of(CategorySuggestion suggestion) {
        return new CategoryRequestView(
            suggestion.id(), suggestion.kind(), suggestion.suggestedName(), suggestion.status().name(),
            suggestion.reviewNote(), suggestion.createdAt());
    }
}
