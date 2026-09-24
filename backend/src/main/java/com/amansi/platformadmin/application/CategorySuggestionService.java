package com.amansi.platformadmin.application;

import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platformadmin.domain.AuditResult;
import com.amansi.platformadmin.domain.Category;
import com.amansi.platformadmin.domain.CategoryKind;
import com.amansi.platformadmin.domain.CategoryRepository;
import com.amansi.platformadmin.domain.CategoryStatus;
import com.amansi.platformadmin.domain.CategorySuggestion;
import com.amansi.platformadmin.domain.CategorySuggestionRepository;
import com.amansi.platformadmin.domain.CategorySuggestionStatus;
import com.amansi.platformadmin.domain.Permission;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import org.jspecify.annotations.Nullable;

import java.time.Clock;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

@NamedInterface
@Service
public class CategorySuggestionService {

    private static final int MAX_REQUESTED_NAME_LENGTH = 80;

    private final CategorySuggestionRepository suggestionRepository;
    private final CategoryRepository categoryRepository;
    private final AuditLogService auditLogService;
    private final Clock clock;

    public CategorySuggestionService(
            CategorySuggestionRepository suggestionRepository, CategoryRepository categoryRepository,
            AuditLogService auditLogService, Clock clock) {
        this.suggestionRepository = suggestionRepository;
        this.categoryRepository = categoryRepository;
        this.auditLogService = auditLogService;
        this.clock = clock;
    }

    @Transactional
    public void submit(CategoryKind kind, String suggestedName, UUID businessId) {
        suggestionRepository.save(CategorySuggestion.submit(kind, suggestedName, businessId, clock.instant()));
    }

    @Transactional
    public CategoryRequestView requestCategory(CategoryKind kind, String name, UUID businessId) {
        var trimmed = name == null ? "" : name.trim();
        if (trimmed.isEmpty() || trimmed.length() > MAX_REQUESTED_NAME_LENGTH) {
            throw new DomainException("the category name must be between 1 and " + MAX_REQUESTED_NAME_LENGTH + " characters");
        }
        boolean alreadyExists = categoryRepository.findByKind(kind).stream()
            .anyMatch(category -> category.status() == CategoryStatus.ACTIVE && category.name().equalsIgnoreCase(trimmed));
        if (alreadyExists) {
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

    public record CategoryRequestView(
            UUID id, CategoryKind kind, String name, String status, @Nullable String reviewNote, Instant createdAt) {

        static CategoryRequestView of(CategorySuggestion suggestion) {
            return new CategoryRequestView(
                suggestion.id(), suggestion.kind(), suggestion.suggestedName(), suggestion.status().name(),
                suggestion.reviewNote(), suggestion.createdAt());
        }
    }

    @RequiresPermission(Permission.CATEGORY_SUGGESTION_REVIEW)
    public List<CategorySuggestion> listPending() {
        return suggestionRepository.findByStatus(CategorySuggestionStatus.PENDING);
    }

    @RequiresPermission(Permission.CATEGORY_SUGGESTION_REVIEW)
    @Transactional
    public Category approve(UUID suggestionId, int displayOrder) {
        var suggestion = findOrThrow(suggestionId);
        var category = Category.create(suggestion.kind(), suggestion.suggestedName(), displayOrder, clock.instant());
        categoryRepository.save(category);
        suggestion.approve(category.id(), clock.instant());
        suggestionRepository.save(suggestion);
        audit("CATEGORY_SUGGESTION_APPROVED", suggestionId);
        return category;
    }

    @RequiresPermission(Permission.CATEGORY_SUGGESTION_REVIEW)
    @Transactional
    public void reject(UUID suggestionId, String note) {
        var suggestion = findOrThrow(suggestionId);
        suggestion.reject(note, clock.instant());
        suggestionRepository.save(suggestion);
        audit("CATEGORY_SUGGESTION_REJECTED", suggestionId);
    }

    @RequiresPermission(Permission.CATEGORY_SUGGESTION_REVIEW)
    @Transactional
    public void mergeInto(UUID suggestionId, UUID existingCategoryId) {
        var suggestion = findOrThrow(suggestionId);
        var existing = categoryRepository.findById(existingCategoryId)
            .orElseThrow(() -> new ResourceNotFoundException("category not found: " + existingCategoryId));
        if (existing.kind() != suggestion.kind()) {
            throw new DomainException("a suggestion can only be merged into a category of the same kind");
        }
        suggestion.mergeInto(existing.id(), clock.instant());
        suggestionRepository.save(suggestion);
        audit("CATEGORY_SUGGESTION_MERGED", suggestionId);
    }

    private CategorySuggestion findOrThrow(UUID suggestionId) {
        return suggestionRepository.findById(suggestionId)
            .orElseThrow(() -> new ResourceNotFoundException("category suggestion not found: " + suggestionId));
    }

    private void audit(String action, UUID suggestionId) {
        var actorId = AdminActorContext.current().map(ResolvedAdminActor::adminId).orElse(null);
        auditLogService.record(actorId, action, "CategorySuggestion", suggestionId.toString(), AuditResult.SUCCESS, null, null, null);
    }
}
