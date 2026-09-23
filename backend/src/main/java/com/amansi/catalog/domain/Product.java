package com.amansi.catalog.domain;

import com.amansi.platform.api.DomainException;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.TenantId;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

public class Product {

    private final UUID id;
    private final TenantId businessId;
    private UUID categoryId;
    private String name;
    private @Nullable String description;
    private Money basePrice;
    private @Nullable String imageUrl;
    private ProductStatus status;
    private final List<OptionGroup> optionGroups = new ArrayList<>();
    private final Instant createdAt;

    private Product(
            UUID id, TenantId businessId, UUID categoryId, String name, @Nullable String description,
            Money basePrice, @Nullable String imageUrl, ProductStatus status, Instant createdAt) {
        this.id = id;
        this.businessId = businessId;
        this.categoryId = categoryId;
        this.name = name;
        this.description = description;
        this.basePrice = basePrice;
        this.imageUrl = imageUrl;
        this.status = status;
        this.createdAt = createdAt;
    }

    public static Product create(
            TenantId businessId, UUID categoryId, String name, @Nullable String description,
            Money basePrice, @Nullable String imageUrl, Instant now) {
        validateName(name);
        return new Product(UUID.randomUUID(), businessId, categoryId, name, description, basePrice, imageUrl,
            ProductStatus.ACTIVE, now);
    }

    public static Product reconstitute(
            UUID id, TenantId businessId, UUID categoryId, String name, @Nullable String description,
            Money basePrice, @Nullable String imageUrl, ProductStatus status, List<OptionGroup> optionGroups,
            Instant createdAt) {
        var product = new Product(id, businessId, categoryId, name, description, basePrice, imageUrl, status, createdAt);
        product.optionGroups.addAll(optionGroups);
        return product;
    }

    private static void validateName(String name) {
        if (name == null || name.isBlank()) {
            throw new IllegalArgumentException("product name must not be blank");
        }
    }

    public void rename(String newName) {
        validateName(newName);
        this.name = newName;
    }

    public void updateDescription(@Nullable String newDescription) {
        this.description = newDescription;
    }

    public void updatePrice(Money newPrice) {
        this.basePrice = newPrice;
    }

    public void changeCategory(UUID newCategoryId) {
        this.categoryId = newCategoryId;
    }

    public void updateImageUrl(@Nullable String newImageUrl) {
        this.imageUrl = newImageUrl;
    }

    public void activate() {
        status = ProductStatus.ACTIVE;
    }

    public void deactivate() {
        status = ProductStatus.INACTIVE;
    }

    public void addOptionGroup(OptionGroup optionGroup) {
        optionGroups.add(optionGroup);
    }

    public void removeOptionGroup(UUID optionGroupId) {
        boolean removed = optionGroups.removeIf(group -> group.id().equals(optionGroupId));
        if (!removed) {
            throw new DomainException("option group not found on product: " + optionGroupId);
        }
    }

    public UUID id() {
        return id;
    }

    public TenantId businessId() {
        return businessId;
    }

    public UUID categoryId() {
        return categoryId;
    }

    public String name() {
        return name;
    }

    public @Nullable String description() {
        return description;
    }

    public Money basePrice() {
        return basePrice;
    }

    public @Nullable String imageUrl() {
        return imageUrl;
    }

    public ProductStatus status() {
        return status;
    }

    public List<OptionGroup> optionGroups() {
        return List.copyOf(optionGroups);
    }

    public Instant createdAt() {
        return createdAt;
    }
}
