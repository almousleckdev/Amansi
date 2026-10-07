package com.amansi.vendormanagement.interfaces;

import com.amansi.platformadmin.application.CategoryRequestView;
import java.time.Instant;
import java.util.UUID;
import org.jspecify.annotations.Nullable;

public record CategoryRequestResponse(
        UUID id, String kind, String name, String status, @Nullable String reviewNote, Instant createdAt) {

    static CategoryRequestResponse from(CategoryRequestView view) {
        return new CategoryRequestResponse(
            view.id(), view.kind().name(), view.name(), view.status(), view.reviewNote(), view.createdAt());
    }
}
