package com.amansi.platformadmin.application;

import com.amansi.platformadmin.domain.Category;
import com.amansi.platformadmin.domain.CategoryHierarchy;
import com.amansi.platformadmin.domain.CategoryRepository;
import com.amansi.platformadmin.domain.CategorySlug;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.util.UUID;

@Component
class CategoryFactory {

    private final CategoryRepository repository;
    private final Clock clock;

    CategoryFactory(CategoryRepository repository, Clock clock) {
        this.repository = repository;
        this.clock = clock;
    }

    Category create(
            CategoryHierarchy hierarchy, @Nullable UUID parentId, String name, @Nullable String description,
            @Nullable String iconUrl, @Nullable String imageUrl) {
        return Category.create(
            parentId, name, uniqueSlug(name), description, nextDisplayOrder(hierarchy, parentId), iconUrl, imageUrl,
            clock.instant());
    }

    int nextDisplayOrder(CategoryHierarchy hierarchy, @Nullable UUID parentId) {
        var siblings = parentId == null ? hierarchy.roots() : hierarchy.childrenOf(parentId);
        return siblings.stream().mapToInt(Category::displayOrder).max().orElse(0) + 1;
    }

    private CategorySlug uniqueSlug(String name) {
        var base = CategorySlug.fromName(name);
        var slug = base;
        int suffix = 2;
        while (repository.slugExists(slug)) {
            slug = base.withSuffix(suffix++);
        }
        return slug;
    }
}
