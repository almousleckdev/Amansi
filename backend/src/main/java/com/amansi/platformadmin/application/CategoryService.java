package com.amansi.platformadmin.application;

import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platformadmin.domain.AuditResult;
import com.amansi.platformadmin.domain.Category;
import com.amansi.platformadmin.domain.CategoryKind;
import com.amansi.platformadmin.domain.CategoryRepository;
import com.amansi.platformadmin.domain.CategoryStatus;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.sharedkernel.BusinessType;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@NamedInterface
@Service
public class CategoryService {

    private final CategoryRepository repository;
    private final AuditLogService auditLogService;
    private final Clock clock;

    public CategoryService(CategoryRepository repository, AuditLogService auditLogService, Clock clock) {
        this.repository = repository;
        this.auditLogService = auditLogService;
        this.clock = clock;
    }

    @RequiresPermission(Permission.CATEGORY_CREATE)
    @Transactional
    public Category create(CategoryKind kind, String name, int displayOrder) {
        var category = Category.create(kind, name, displayOrder, clock.instant());
        repository.save(category);
        audit("CATEGORY_CREATED", category.id());
        return category;
    }

    @RequiresPermission(Permission.CATEGORY_UPDATE)
    @Transactional
    public void rename(UUID categoryId, String newName) {
        var category = findOrThrow(categoryId);
        category.rename(newName);
        repository.save(category);
        audit("CATEGORY_UPDATED", categoryId);
    }

    @RequiresPermission(Permission.CATEGORY_UPDATE)
    @Transactional
    public void reorder(UUID categoryId, int newDisplayOrder) {
        var category = findOrThrow(categoryId);
        category.reorder(newDisplayOrder);
        repository.save(category);
        audit("CATEGORY_UPDATED", categoryId);
    }

    @RequiresPermission(Permission.CATEGORY_DEPRECATE)
    @Transactional
    public void deprecate(UUID categoryId) {
        var category = findOrThrow(categoryId);
        category.deprecate();
        repository.save(category);
        audit("CATEGORY_DEPRECATED", categoryId);
    }

    @RequiresPermission(Permission.CATEGORY_DEPRECATE)
    @Transactional
    public void reactivate(UUID categoryId) {
        var category = findOrThrow(categoryId);
        category.reactivate();
        repository.save(category);
        audit("CATEGORY_REACTIVATED", categoryId);
    }

    @RequiresPermission(Permission.CATEGORY_READ)
    public List<Category> listByKind(CategoryKind kind) {
        return repository.findByKind(kind);
    }

    public List<Category> listActiveByKind(CategoryKind kind) {
        return repository.findByKind(kind).stream()
            .filter(category -> category.status() == CategoryStatus.ACTIVE)
            .toList();
    }

    public List<Category> listActiveByKindRecommendedFor(CategoryKind kind, BusinessType businessType) {
        return listActiveByKind(kind).stream()
            .filter(category -> category.isRecommendedFor(businessType))
            .toList();
    }

    public Optional<CategoryRef> findActiveCuisineCategory(UUID categoryId) {
        return repository.findById(categoryId)
            .filter(category -> category.kind() == CategoryKind.CUISINE && category.status() == CategoryStatus.ACTIVE)
            .map(category -> new CategoryRef(category.id(), category.name()));
    }

    public List<String> namesOf(java.util.Collection<UUID> categoryIds) {
        return categoryIds.stream()
            .map(repository::findById)
            .flatMap(Optional::stream)
            .map(Category::name)
            .toList();
    }

    public List<CategoryRef> refsOf(java.util.Collection<UUID> categoryIds) {
        return categoryIds.stream()
            .map(repository::findById)
            .flatMap(Optional::stream)
            .map(category -> new CategoryRef(category.id(), category.name()))
            .toList();
    }

    public Optional<CategoryRef> findActiveMenuCategory(UUID categoryId) {
        return repository.findById(categoryId)
            .filter(category -> category.kind() == CategoryKind.MENU && category.status() == CategoryStatus.ACTIVE)
            .map(category -> new CategoryRef(category.id(), category.name()));
    }

    public List<CategoryRef> listActiveMenuCategories() {
        return listActiveByKind(CategoryKind.MENU).stream()
            .map(category -> new CategoryRef(category.id(), category.name()))
            .toList();
    }

    public record CategoryRef(UUID id, String name) {
    }

    private Category findOrThrow(UUID categoryId) {
        return repository.findById(categoryId)
            .orElseThrow(() -> new ResourceNotFoundException("category not found: " + categoryId));
    }

    private void audit(String action, UUID categoryId) {
        var actorId = AdminActorContext.current().map(ResolvedAdminActor::adminId).orElse(null);
        auditLogService.record(actorId, action, "Category", categoryId.toString(), AuditResult.SUCCESS, null, null, null);
    }
}
