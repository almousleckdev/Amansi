package com.amansi.platformadmin.application;

import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platformadmin.domain.CategoryHierarchy;
import com.amansi.platformadmin.domain.CategoryRepository;
import com.amansi.platformadmin.domain.CategoryStatus;
import com.amansi.platformadmin.domain.CategorySuggestion;
import com.amansi.platformadmin.domain.CategorySuggestionKind;
import com.amansi.platformadmin.domain.CategorySuggestionRepository;
import com.amansi.platformadmin.domain.CategorySuggestionStatus;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.platformadmin.domain.ProductCategory;
import com.amansi.platformadmin.domain.ProductCategoryRepository;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.time.Clock;
import java.util.List;
import java.util.UUID;

@NamedInterface
@Service
public class CategorySuggestionService {

    private static final int MAX_REQUESTED_NAME_LENGTH = 80;
    private static final String RESOURCE_TYPE = "CategorySuggestion";

    private final CategorySuggestionRepository suggestionRepository;
    private final CategoryRepository categoryRepository;
    private final ProductCategoryRepository productCategoryRepository;
    private final CategoryFactory categoryFactory;
    private final AdminActionAuditor auditor;
    private final CategoryMediaUploader mediaUploader;
    private final Clock clock;

    public CategorySuggestionService(
            CategorySuggestionRepository suggestionRepository, CategoryRepository categoryRepository,
            ProductCategoryRepository productCategoryRepository, CategoryFactory categoryFactory,
            AdminActionAuditor auditor, CategoryMediaUploader mediaUploader, Clock clock) {
        this.suggestionRepository = suggestionRepository;
        this.categoryRepository = categoryRepository;
        this.productCategoryRepository = productCategoryRepository;
        this.categoryFactory = categoryFactory;
        this.auditor = auditor;
        this.mediaUploader = mediaUploader;
        this.clock = clock;
    }

    @Transactional
    public void submit(CategorySuggestionKind kind, String suggestedName, UUID businessId) {
        suggestionRepository.save(CategorySuggestion.submit(kind, suggestedName, businessId, clock.instant()));
    }

    @Transactional
    public CategoryRequestView requestCategory(CategorySuggestionKind kind, String name, UUID businessId) {
        var trimmed = name == null ? "" : name.trim();
        if (trimmed.isEmpty() || trimmed.length() > MAX_REQUESTED_NAME_LENGTH) {
            throw new DomainException("the category name must be between 1 and " + MAX_REQUESTED_NAME_LENGTH + " characters");
        }
        if (activeCategoryNamed(kind, trimmed)) {
            throw new DomainException("a category named \"" + trimmed + "\" already exists");
        }
        boolean alreadyRequested = suggestionRepository.findByBusinessId(businessId).stream()
            .anyMatch(suggestion -> suggestion.kind() == kind
                && suggestion.status() == CategorySuggestionStatus.PENDING
                && suggestion.suggestedName().equalsIgnoreCase(trimmed));
        if (alreadyRequested) {
            throw new DomainException("you have already requested \"" + trimmed + "\"");
        }
        var suggestion = CategorySuggestion.submit(kind, trimmed, businessId, clock.instant());
        suggestionRepository.save(suggestion);
        return CategoryRequestView.of(suggestion);
    }

    @Transactional(readOnly = true)
    public List<CategoryRequestView> listRequestsOf(UUID businessId) {
        return suggestionRepository.findByBusinessId(businessId).stream().map(CategoryRequestView::of).toList();
    }

    @RequiresPermission(Permission.CATEGORY_SUGGESTION_REVIEW)
    public List<CategorySuggestion> listPending() {
        return suggestionRepository.findByStatus(CategorySuggestionStatus.PENDING);
    }

    @RequiresPermission(Permission.CATEGORY_SUGGESTION_REVIEW)
    @Transactional
    public CategoryRef approve(
            UUID suggestionId, @Nullable UUID parentId, int displayOrder, @Nullable MultipartFile image) {
        var suggestion = findOrThrow(suggestionId);
        var created = suggestion.kind() == CategorySuggestionKind.BUSINESS
            ? createBusinessCategory(suggestion, parentId, image)
            : createProductCategory(suggestion, displayOrder, image);
        suggestion.approve(created.id(), clock.instant());
        suggestionRepository.save(suggestion);
        audit("CATEGORY_SUGGESTION_APPROVED", suggestionId);
        return created;
    }

    @RequiresPermission(Permission.CATEGORY_SUGGESTION_REVIEW)
    @Transactional
    public void reject(UUID suggestionId, @Nullable String note) {
        var suggestion = findOrThrow(suggestionId);
        suggestion.reject(note, clock.instant());
        suggestionRepository.save(suggestion);
        audit("CATEGORY_SUGGESTION_REJECTED", suggestionId);
    }

    @RequiresPermission(Permission.CATEGORY_SUGGESTION_REVIEW)
    @Transactional
    public void mergeInto(UUID suggestionId, UUID existingCategoryId) {
        var suggestion = findOrThrow(suggestionId);
        requireExisting(suggestion.kind(), existingCategoryId);
        suggestion.mergeInto(existingCategoryId, clock.instant());
        suggestionRepository.save(suggestion);
        audit("CATEGORY_SUGGESTION_MERGED", suggestionId);
    }

    private CategoryRef createBusinessCategory(
            CategorySuggestion suggestion, @Nullable UUID parentId, @Nullable MultipartFile image) {
        var hierarchy = new CategoryHierarchy(categoryRepository.findAll());
        if (parentId != null) {
            hierarchy.requireCanHaveChild(parentId);
        }
        var iconUrl = image == null || image.isEmpty() ? null : mediaUploader.uploadIcon(image);
        var category = categoryFactory.create(hierarchy, parentId, suggestion.suggestedName(), null, iconUrl, null);
        categoryRepository.save(category);
        return new CategoryRef(category.id(), category.name());
    }

    private CategoryRef createProductCategory(
            CategorySuggestion suggestion, int displayOrder, @Nullable MultipartFile logo) {
        if (logo == null) {
            throw new DomainException("a product category needs a logo");
        }
        var category = ProductCategory.create(
            suggestion.suggestedName(), displayOrder, mediaUploader.uploadProductLogo(logo), clock.instant());
        productCategoryRepository.save(category);
        return new CategoryRef(category.id(), category.name());
    }

    private boolean activeCategoryNamed(CategorySuggestionKind kind, String name) {
        if (kind == CategorySuggestionKind.BUSINESS) {
            return categoryRepository.findAll().stream()
                .anyMatch(category -> category.isActive() && category.name().equalsIgnoreCase(name));
        }
        return productCategoryRepository.findAll().stream()
            .anyMatch(category -> category.status() == CategoryStatus.ACTIVE && category.name().equalsIgnoreCase(name));
    }

    private void requireExisting(CategorySuggestionKind kind, UUID existingCategoryId) {
        boolean exists = kind == CategorySuggestionKind.BUSINESS
            ? categoryRepository.findById(existingCategoryId).isPresent()
            : productCategoryRepository.findById(existingCategoryId).isPresent();
        if (!exists) {
            throw new ResourceNotFoundException("category not found: " + existingCategoryId);
        }
    }

    private CategorySuggestion findOrThrow(UUID suggestionId) {
        return suggestionRepository.findById(suggestionId)
            .orElseThrow(() -> new ResourceNotFoundException("category suggestion not found: " + suggestionId));
    }

    private void audit(String action, UUID suggestionId) {
        auditor.record(action, RESOURCE_TYPE, suggestionId.toString(), null);
    }
}
