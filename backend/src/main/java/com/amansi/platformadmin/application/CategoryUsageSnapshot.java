package com.amansi.platformadmin.application;

import com.amansi.platformadmin.domain.CategoryHierarchy;

import java.util.HashSet;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

class CategoryUsageSnapshot {

    private final Map<UUID, Set<UUID>> businessesByCategory;

    CategoryUsageSnapshot(Map<UUID, Set<UUID>> businessesByCategory) {
        this.businessesByCategory = businessesByCategory;
    }

    int directBusinessCount(UUID categoryId) {
        return businessesByCategory.getOrDefault(categoryId, Set.of()).size();
    }

    int totalBusinessCount(UUID categoryId, CategoryHierarchy hierarchy) {
        var businesses = new HashSet<UUID>();
        for (UUID id : hierarchy.subtreeIdsOf(categoryId)) {
            businesses.addAll(businessesByCategory.getOrDefault(id, Set.of()));
        }
        return businesses.size();
    }
}
