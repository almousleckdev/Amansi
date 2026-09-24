package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.domain.CategorySuggestion;

import java.time.Instant;
import java.util.UUID;

public record CategorySuggestionResponse(
    UUID id, String kind, String suggestedName, UUID businessId, String status, Instant createdAt) {

    public static CategorySuggestionResponse from(CategorySuggestion suggestion) {
        return new CategorySuggestionResponse(
            suggestion.id(), suggestion.kind().name(), suggestion.suggestedName(), suggestion.businessId(),
            suggestion.status().name(), suggestion.createdAt());
    }
}
