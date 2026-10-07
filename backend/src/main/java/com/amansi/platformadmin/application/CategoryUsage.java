package com.amansi.platformadmin.application;

import org.springframework.stereotype.Component;

import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.UUID;

@Component
class CategoryUsage {

    private final List<CategoryUsageReader> readers;

    CategoryUsage(List<CategoryUsageReader> readers) {
        this.readers = readers;
    }

    CategoryUsageSnapshot snapshot() {
        var businessesByCategory = new HashMap<UUID, Set<UUID>>();
        for (CategoryUsageReader reader : readers) {
            for (BusinessCategoryLink link : reader.businessLinks()) {
                businessesByCategory.computeIfAbsent(link.categoryId(), key -> new HashSet<>()).add(link.businessId());
            }
        }
        return new CategoryUsageSnapshot(businessesByCategory);
    }
}
