package com.amansi.platformadmin.application;

import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platformadmin.domain.Category;
import com.amansi.platformadmin.domain.CategoryHierarchy;
import com.amansi.platformadmin.domain.CategoryRepository;
import com.amansi.platformadmin.domain.CategorySuggestionRepository;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.sharedkernel.BusinessType;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.time.Clock;
import java.util.List;
import java.util.Objects;
import java.util.Set;
import java.util.UUID;

@NamedInterface
@Service
public class CategoryService {

    private static final String RESOURCE_TYPE = "Category";

    private final CategoryRepository repository;
    private final CategorySuggestionRepository suggestionRepository;
    private final CategoryFactory factory;
    private final CategoryUsage usage;
    private final AdminActionAuditor auditor;
    private final CategoryMediaUploader mediaUploader;
    private final Clock clock;

    public CategoryService(
            CategoryRepository repository, CategorySuggestionRepository suggestionRepository, CategoryFactory factory,
            CategoryUsage usage, AdminActionAuditor auditor, CategoryMediaUploader mediaUploader, Clock clock) {
        this.repository = repository;
        this.suggestionRepository = suggestionRepository;
        this.factory = factory;
        this.usage = usage;
        this.auditor = auditor;
        this.mediaUploader = mediaUploader;
        this.clock = clock;
    }

    @RequiresPermission(Permission.CATEGORY_CREATE)
    @Transactional
    public Category create(
            @Nullable UUID parentId, String name, @Nullable String description, @Nullable MultipartFile icon,
            @Nullable MultipartFile image) {
        var hierarchy = currentHierarchy();
        if (parentId != null) {
            hierarchy.requireCanHaveChild(parentId);
        }
        var category = newCategory(hierarchy, parentId, name, description, icon, image);
        repository.save(category);
        audit("CATEGORY_CREATED", category.id());
        return category;
    }

    @RequiresPermission(Permission.CATEGORY_UPDATE)
    @Transactional
    public Category update(UUID categoryId, String name, @Nullable String description, @Nullable UUID parentId) {
        var hierarchy = currentHierarchy();
        var category = findOrThrow(hierarchy, categoryId);
        var now = clock.instant();
        category.rename(name, now);
        category.describe(description, now);
        if (!Objects.equals(category.parentId(), parentId)) {
            relocate(hierarchy, category, parentId);
        }
        repository.save(category);
        audit("CATEGORY_UPDATED", categoryId);
        return category;
    }

    @RequiresPermission(Permission.CATEGORY_UPDATE)
    @Transactional
    public Category replaceBusinessTypes(UUID categoryId, Set<BusinessType> businessTypes) {
        var category = findOrThrow(categoryId);
        category.replaceBusinessTypes(businessTypes, clock.instant());
        repository.save(category);
        audit("CATEGORY_UPDATED", categoryId);
        return category;
    }

    @RequiresPermission(Permission.CATEGORY_UPDATE)
    @Transactional
    public void reorder(@Nullable UUID parentId, List<UUID> orderedIds) {
        var changed = currentHierarchy().reorderChildren(parentId, orderedIds, clock.instant());
        repository.saveAll(changed);
        audit("CATEGORY_REORDERED", parentId);
    }

    @RequiresPermission(Permission.CATEGORY_UPDATE)
    @Transactional
    public Category replaceIcon(UUID categoryId, MultipartFile icon) {
        var category = findOrThrow(categoryId);
        category.replaceIcon(mediaUploader.uploadIcon(icon), clock.instant());
        repository.save(category);
        audit("CATEGORY_ICON_CHANGED", categoryId);
        return category;
    }

    @RequiresPermission(Permission.CATEGORY_UPDATE)
    @Transactional
    public Category replaceImage(UUID categoryId, MultipartFile image) {
        var category = findOrThrow(categoryId);
        category.replaceImage(mediaUploader.uploadImage(image), clock.instant());
        repository.save(category);
        audit("CATEGORY_IMAGE_CHANGED", categoryId);
        return category;
    }

    @RequiresPermission(Permission.CATEGORY_UPDATE)
    @Transactional
    public Category removeImage(UUID categoryId) {
        var category = findOrThrow(categoryId);
        category.removeImage(clock.instant());
        repository.save(category);
        audit("CATEGORY_IMAGE_REMOVED", categoryId);
        return category;
    }

    @RequiresPermission(Permission.CATEGORY_DEPRECATE)
    @Transactional
    public void deprecate(UUID categoryId) {
        var hierarchy = currentHierarchy();
        findOrThrow(hierarchy, categoryId);
        var changed = hierarchy.deprecateSubtree(categoryId, clock.instant());
        repository.saveAll(changed);
        audit("CATEGORY_DEPRECATED", categoryId);
    }

    @RequiresPermission(Permission.CATEGORY_DEPRECATE)
    @Transactional
    public void reactivate(UUID categoryId) {
        var hierarchy = currentHierarchy();
        var category = findOrThrow(hierarchy, categoryId);
        hierarchy.requireCanReactivate(categoryId);
        category.reactivate(clock.instant());
        repository.save(category);
        audit("CATEGORY_REACTIVATED", categoryId);
    }

    @RequiresPermission(Permission.CATEGORY_DEPRECATE)
    @Transactional
    public void delete(UUID categoryId) {
        var hierarchy = currentHierarchy();
        var category = findOrThrow(hierarchy, categoryId);
        if (hierarchy.hasChildren(categoryId)) {
            throw new DomainException("\"" + category.name() + "\" has subcategories. Move or delete them first");
        }
        int businesses = usage.snapshot().directBusinessCount(categoryId);
        if (businesses > 0) {
            throw new DomainException(
                "\"" + category.name() + "\" is used by " + businesses + " business(es). Deprecate it instead");
        }
        if (suggestionRepository.existsByResultingCategoryId(categoryId)) {
            throw new DomainException("\"" + category.name() + "\" came from a vendor suggestion. Deprecate it instead");
        }
        repository.delete(categoryId);
        audit("CATEGORY_DELETED", categoryId);
    }

    private Category newCategory(
            CategoryHierarchy hierarchy, @Nullable UUID parentId, String name, @Nullable String description,
            @Nullable MultipartFile icon, @Nullable MultipartFile image) {
        var iconUrl = icon == null || icon.isEmpty() ? null : mediaUploader.uploadIcon(icon);
        var imageUrl = image == null || image.isEmpty() ? null : mediaUploader.uploadImage(image);
        return factory.create(hierarchy, parentId, name, description, iconUrl, imageUrl);
    }

    private void relocate(CategoryHierarchy hierarchy, Category category, @Nullable UUID newParentId) {
        var now = clock.instant();
        if (newParentId == null) {
            category.moveToTopLevel(now);
        } else {
            hierarchy.requireCanMove(category.id(), newParentId);
            category.moveUnder(newParentId, now);
        }
        category.reorder(factory.nextDisplayOrder(hierarchy, newParentId), now);
        audit("CATEGORY_MOVED", category.id());
    }

    private CategoryHierarchy currentHierarchy() {
        return new CategoryHierarchy(repository.findAll());
    }

    private Category findOrThrow(UUID categoryId) {
        return repository.findById(categoryId)
            .orElseThrow(() -> new ResourceNotFoundException("category not found: " + categoryId));
    }

    private Category findOrThrow(CategoryHierarchy hierarchy, UUID categoryId) {
        return hierarchy.find(categoryId)
            .orElseThrow(() -> new ResourceNotFoundException("category not found: " + categoryId));
    }

    private void audit(String action, @Nullable UUID categoryId) {
        auditor.record(action, RESOURCE_TYPE, categoryId == null ? "root" : categoryId.toString(), null);
    }
}
