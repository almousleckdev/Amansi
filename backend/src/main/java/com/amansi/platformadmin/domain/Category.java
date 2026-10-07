package com.amansi.platformadmin.domain;

import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.DomainException;
import com.amansi.sharedkernel.BusinessType;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.EnumSet;
import java.util.Set;
import java.util.UUID;

public class Category {

    public static final int MAX_NAME_LENGTH = 80;
    public static final int MAX_DESCRIPTION_LENGTH = 500;

    private final UUID id;
    private @Nullable UUID parentId;
    private String name;
    private final CategorySlug slug;
    private @Nullable String description;
    private @Nullable String iconUrl;
    private @Nullable String imageUrl;
    private int displayOrder;
    private CategoryStatus status;
    private final Instant createdAt;
    private Instant updatedAt;
    private final Set<BusinessType> businessTypes;

    private Category(
            UUID id, @Nullable UUID parentId, String name, CategorySlug slug, @Nullable String description,
            @Nullable String iconUrl, @Nullable String imageUrl, int displayOrder, CategoryStatus status,
            Instant createdAt, Instant updatedAt, Set<BusinessType> businessTypes) {
        this.id = id;
        this.parentId = parentId;
        this.name = name;
        this.slug = slug;
        this.description = description;
        this.iconUrl = iconUrl;
        this.imageUrl = imageUrl;
        this.displayOrder = displayOrder;
        this.status = status;
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
        this.businessTypes = businessTypes.isEmpty() ? EnumSet.noneOf(BusinessType.class) : EnumSet.copyOf(businessTypes);
    }

    public static Category create(
            @Nullable UUID parentId, String name, CategorySlug slug, @Nullable String description, int displayOrder,
            @Nullable String iconUrl, @Nullable String imageUrl, Instant now) {
        return new Category(
            UUID.randomUUID(), parentId, requireName(name), slug, normalizedDescription(description), iconUrl,
            imageUrl, displayOrder, CategoryStatus.ACTIVE, now, now, Set.of());
    }

    public static Category reconstitute(
            UUID id, @Nullable UUID parentId, String name, CategorySlug slug, @Nullable String description,
            @Nullable String iconUrl, @Nullable String imageUrl, int displayOrder, CategoryStatus status,
            Instant createdAt, Instant updatedAt, Set<BusinessType> businessTypes) {
        return new Category(
            id, parentId, name, slug, description, iconUrl, imageUrl, displayOrder, status, createdAt, updatedAt,
            businessTypes);
    }

    private static String requireName(String name) {
        if (name == null || name.isBlank()) {
            throw new DomainException("the category name must not be blank");
        }
        var trimmed = name.trim();
        if (trimmed.length() > MAX_NAME_LENGTH) {
            throw new DomainException("the category name must be at most " + MAX_NAME_LENGTH + " characters");
        }
        return trimmed;
    }

    private static @Nullable String normalizedDescription(@Nullable String description) {
        if (description == null || description.isBlank()) {
            return null;
        }
        var trimmed = description.trim();
        if (trimmed.length() > MAX_DESCRIPTION_LENGTH) {
            throw new DomainException("the description must be at most " + MAX_DESCRIPTION_LENGTH + " characters");
        }
        return trimmed;
    }

    public void rename(String newName, Instant now) {
        this.name = requireName(newName);
        touch(now);
    }

    public void describe(@Nullable String newDescription, Instant now) {
        this.description = normalizedDescription(newDescription);
        touch(now);
    }

    public void moveUnder(UUID newParentId, Instant now) {
        if (newParentId.equals(id)) {
            throw new DomainException("a category cannot be its own parent");
        }
        this.parentId = newParentId;
        touch(now);
    }

    public void moveToTopLevel(Instant now) {
        this.parentId = null;
        touch(now);
    }

    public void reorder(int newDisplayOrder, Instant now) {
        this.displayOrder = newDisplayOrder;
        touch(now);
    }

    public void replaceIcon(String newIconUrl, Instant now) {
        this.iconUrl = newIconUrl;
        touch(now);
    }

    public void replaceImage(String newImageUrl, Instant now) {
        this.imageUrl = newImageUrl;
        touch(now);
    }

    public void removeImage(Instant now) {
        this.imageUrl = null;
        touch(now);
    }

    public void replaceBusinessTypes(Set<BusinessType> newBusinessTypes, Instant now) {
        businessTypes.clear();
        businessTypes.addAll(newBusinessTypes);
        touch(now);
    }

    public void deprecate(Instant now) {
        if (status != CategoryStatus.ACTIVE) {
            throw new ConflictException("this category is already deprecated");
        }
        status = CategoryStatus.DEPRECATED;
        touch(now);
    }

    public void reactivate(Instant now) {
        if (status != CategoryStatus.DEPRECATED) {
            throw new ConflictException("this category is already active");
        }
        status = CategoryStatus.ACTIVE;
        touch(now);
    }

    public boolean isActive() {
        return status == CategoryStatus.ACTIVE;
    }

    public boolean isTopLevel() {
        return parentId == null;
    }

    private void touch(Instant now) {
        this.updatedAt = now;
    }

    public UUID id() {
        return id;
    }

    public @Nullable UUID parentId() {
        return parentId;
    }

    public String name() {
        return name;
    }

    public CategorySlug slug() {
        return slug;
    }

    public @Nullable String description() {
        return description;
    }

    public @Nullable String iconUrl() {
        return iconUrl;
    }

    public @Nullable String imageUrl() {
        return imageUrl;
    }

    public int displayOrder() {
        return displayOrder;
    }

    public CategoryStatus status() {
        return status;
    }

    public Instant createdAt() {
        return createdAt;
    }

    public Instant updatedAt() {
        return updatedAt;
    }

    public Set<BusinessType> businessTypes() {
        return Set.copyOf(businessTypes);
    }
}
