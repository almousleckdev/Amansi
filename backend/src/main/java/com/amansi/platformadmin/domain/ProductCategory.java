package com.amansi.platformadmin.domain;

import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.DomainException;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public class ProductCategory {

    private final UUID id;
    private String name;
    private int displayOrder;
    private CategoryStatus status;
    private final Instant createdAt;
    private @Nullable String logoUrl;

    private ProductCategory(
            UUID id, String name, int displayOrder, CategoryStatus status, Instant createdAt,
            @Nullable String logoUrl) {
        this.id = id;
        this.name = name;
        this.displayOrder = displayOrder;
        this.status = status;
        this.createdAt = createdAt;
        this.logoUrl = logoUrl;
    }

    public static ProductCategory create(String name, int displayOrder, String logoUrl, Instant now) {
        return new ProductCategory(
            UUID.randomUUID(), requireName(name), displayOrder, CategoryStatus.ACTIVE, now, requireLogo(logoUrl));
    }

    public static ProductCategory reconstitute(
            UUID id, String name, int displayOrder, CategoryStatus status, Instant createdAt,
            @Nullable String logoUrl) {
        return new ProductCategory(id, name, displayOrder, status, createdAt, logoUrl);
    }

    private static String requireName(String name) {
        if (name == null || name.isBlank()) {
            throw new DomainException("the product category name must not be blank");
        }
        return name.trim();
    }

    private static String requireLogo(String logoUrl) {
        if (logoUrl == null || logoUrl.isBlank()) {
            throw new DomainException("a product category must have a logo");
        }
        return logoUrl;
    }

    public void rename(String newName) {
        this.name = requireName(newName);
    }

    public void reorder(int newDisplayOrder) {
        this.displayOrder = newDisplayOrder;
    }

    public void replaceLogo(String newLogoUrl) {
        this.logoUrl = requireLogo(newLogoUrl);
    }

    public void deprecate() {
        if (status != CategoryStatus.ACTIVE) {
            throw new ConflictException("this product category is already deprecated");
        }
        status = CategoryStatus.DEPRECATED;
    }

    public void reactivate() {
        if (status != CategoryStatus.DEPRECATED) {
            throw new ConflictException("this product category is already active");
        }
        status = CategoryStatus.ACTIVE;
    }

    public boolean isActive() {
        return status == CategoryStatus.ACTIVE;
    }

    public UUID id() {
        return id;
    }

    public String name() {
        return name;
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

    public @Nullable String logoUrl() {
        return logoUrl;
    }
}
