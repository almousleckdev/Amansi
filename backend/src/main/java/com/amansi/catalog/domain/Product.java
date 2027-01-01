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

    public static final int MAX_IMAGES = 6;

    private final UUID id;
    private final TenantId businessId;
    private UUID categoryId;
    private String name;
    private @Nullable String description;
    private Money basePrice;
    private ProductStatus status;
    private final List<ProductImage> images = new ArrayList<>();
    private final List<OptionGroup> optionGroups = new ArrayList<>();
    private final Instant createdAt;
    private @Nullable Instant priceRaisedAt;

    private Product(
            UUID id, TenantId businessId, UUID categoryId, String name, @Nullable String description,
            Money basePrice, ProductStatus status, Instant createdAt) {
        this.id = id;
        this.businessId = businessId;
        this.categoryId = categoryId;
        this.name = name;
        this.description = description;
        this.basePrice = basePrice;
        this.status = status;
        this.createdAt = createdAt;
    }

    public static Product create(
            TenantId businessId, UUID categoryId, String name, @Nullable String description,
            Money basePrice, Instant now) {
        validateName(name);
        return new Product(UUID.randomUUID(), businessId, categoryId, name, description, basePrice,
            ProductStatus.ACTIVE, now);
    }

    public static Product reconstitute(
            UUID id, TenantId businessId, UUID categoryId, String name, @Nullable String description,
            Money basePrice, ProductStatus status, List<ProductImage> images, List<OptionGroup> optionGroups,
            Instant createdAt, @Nullable Instant priceRaisedAt) {
        var product = new Product(id, businessId, categoryId, name, description, basePrice, status, createdAt);
        product.priceRaisedAt = priceRaisedAt;
        product.images.addAll(images);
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

    public boolean isRaisedBy(Money newPrice) {
        return newPrice.amountMinorUnits() > basePrice.amountMinorUnits();
    }

    public void updatePrice(Money newPrice, Instant now) {
        if (isRaisedBy(newPrice)) {
            this.priceRaisedAt = now;
        }
        this.basePrice = newPrice;
    }

    public void changeCategory(UUID newCategoryId) {
        this.categoryId = newCategoryId;
    }

    public ProductImage addImage(String url) {
        if (images.size() >= MAX_IMAGES) {
            throw new DomainException("a product can have at most " + MAX_IMAGES + " images");
        }
        var image = ProductImage.of(url);
        images.add(image);
        return image;
    }

    public void removeImage(UUID imageId) {
        boolean removed = images.removeIf(image -> image.id().equals(imageId));
        if (!removed) {
            throw new DomainException("image not found on product: " + imageId);
        }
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

    public void replaceOptionGroup(UUID optionGroupId, OptionGroup replacement) {
        for (int index = 0; index < optionGroups.size(); index++) {
            if (optionGroups.get(index).id().equals(optionGroupId)) {
                optionGroups.set(index, replacement);
                return;
            }
        }
        throw new DomainException("option group not found on product: " + optionGroupId);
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

    public List<ProductImage> images() {
        return List.copyOf(images);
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

    public @Nullable Instant priceRaisedAt() {
        return priceRaisedAt;
    }
}
