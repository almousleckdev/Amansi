package com.amansi.vendormanagement.application;

import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platformadmin.application.CategoryQueryService;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.UUID;
import java.util.stream.Stream;

@Component
class BusinessCategorySelector {

    private final CategoryQueryService categories;

    BusinessCategorySelector(CategoryQueryService categories) {
        this.categories = categories;
    }

    List<UUID> additionalOf(UUID primaryCategoryId, List<UUID> requestedAdditionalIds) {
        var additionalIds = requestedAdditionalIds.stream()
            .filter(categoryId -> !categoryId.equals(primaryCategoryId))
            .distinct()
            .toList();
        Stream.concat(Stream.of(primaryCategoryId), additionalIds.stream()).forEach(categoryId ->
            categories.findActive(categoryId)
                .orElseThrow(() -> new ResourceNotFoundException("category not found: " + categoryId)));
        return additionalIds;
    }
}
