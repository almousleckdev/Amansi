package com.amansi.platformadmin.application;

import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platformadmin.domain.CategoryStatus;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.platformadmin.domain.ProductCategory;
import com.amansi.platformadmin.domain.ProductCategoryRepository;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.time.Clock;
import java.util.Collection;
import java.util.Comparator;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@NamedInterface
@Service
public class ProductCategoryService {

    private static final String RESOURCE_TYPE = "ProductCategory";

    private final ProductCategoryRepository repository;
    private final AdminActionAuditor auditor;
    private final CategoryMediaUploader mediaUploader;
    private final Clock clock;

    public ProductCategoryService(
            ProductCategoryRepository repository, AdminActionAuditor auditor, CategoryMediaUploader mediaUploader,
            Clock clock) {
        this.repository = repository;
        this.auditor = auditor;
        this.mediaUploader = mediaUploader;
        this.clock = clock;
    }

    @RequiresPermission(Permission.CATEGORY_CREATE)
    @Transactional
    public ProductCategory create(String name, int displayOrder, MultipartFile logo) {
        var category = ProductCategory.create(name, displayOrder, mediaUploader.uploadProductLogo(logo), clock.instant());
        repository.save(category);
        audit("PRODUCT_CATEGORY_CREATED", category.id());
        return category;
    }

    @RequiresPermission(Permission.CATEGORY_UPDATE)
    @Transactional
    public void rename(UUID categoryId, String newName) {
        var category = findOrThrow(categoryId);
        category.rename(newName);
        repository.save(category);
        audit("PRODUCT_CATEGORY_UPDATED", categoryId);
    }

    @RequiresPermission(Permission.CATEGORY_UPDATE)
    @Transactional
    public ProductCategory replaceLogo(UUID categoryId, MultipartFile logo) {
        var category = findOrThrow(categoryId);
        category.replaceLogo(mediaUploader.uploadProductLogo(logo));
        repository.save(category);
        audit("PRODUCT_CATEGORY_LOGO_CHANGED", categoryId);
        return category;
    }

    @RequiresPermission(Permission.CATEGORY_UPDATE)
    @Transactional
    public void reorder(UUID categoryId, int newDisplayOrder) {
        var category = findOrThrow(categoryId);
        category.reorder(newDisplayOrder);
        repository.save(category);
        audit("PRODUCT_CATEGORY_UPDATED", categoryId);
    }

    @RequiresPermission(Permission.CATEGORY_DEPRECATE)
    @Transactional
    public void deprecate(UUID categoryId) {
        var category = findOrThrow(categoryId);
        category.deprecate();
        repository.save(category);
        audit("PRODUCT_CATEGORY_DEPRECATED", categoryId);
    }

    @RequiresPermission(Permission.CATEGORY_DEPRECATE)
    @Transactional
    public void reactivate(UUID categoryId) {
        var category = findOrThrow(categoryId);
        category.reactivate();
        repository.save(category);
        audit("PRODUCT_CATEGORY_REACTIVATED", categoryId);
    }

    @RequiresPermission(Permission.CATEGORY_READ)
    @Transactional(readOnly = true)
    public List<ProductCategory> listAll() {
        return sorted(repository.findAll());
    }

    @Transactional(readOnly = true)
    public List<ProductCategory> listActive() {
        return sorted(repository.findAll().stream().filter(ProductCategory::isActive).toList());
    }

    @Transactional(readOnly = true)
    public Optional<CategoryRef> findActive(UUID categoryId) {
        return repository.findById(categoryId)
            .filter(category -> category.status() == CategoryStatus.ACTIVE)
            .map(ProductCategoryService::refOf);
    }

    @Transactional(readOnly = true)
    public List<CategoryRef> refsOf(Collection<UUID> categoryIds) {
        return categoryIds.stream()
            .map(repository::findById)
            .flatMap(Optional::stream)
            .map(ProductCategoryService::refOf)
            .toList();
    }

    private static List<ProductCategory> sorted(List<ProductCategory> categories) {
        return categories.stream().sorted(Comparator.comparingInt(ProductCategory::displayOrder)).toList();
    }

    private static CategoryRef refOf(ProductCategory category) {
        return new CategoryRef(category.id(), category.name());
    }

    private ProductCategory findOrThrow(UUID categoryId) {
        return repository.findById(categoryId)
            .orElseThrow(() -> new ResourceNotFoundException("product category not found: " + categoryId));
    }

    private void audit(String action, UUID categoryId) {
        auditor.record(action, RESOURCE_TYPE, categoryId.toString(), null);
    }
}
