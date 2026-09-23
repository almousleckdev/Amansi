package com.amansi.platformadmin.domain;

import java.time.Instant;
import java.util.UUID;

public class Category {

    private final UUID id;
    private final CategoryKind kind;
    private String name;
    private int displayOrder;
    private CategoryStatus status;
    private final Instant createdAt;

    private Category(UUID id, CategoryKind kind, String name, int displayOrder, CategoryStatus status, Instant createdAt) {
        this.id = id;
        this.kind = kind;
        this.name = name;
        this.displayOrder = displayOrder;
        this.status = status;
        this.createdAt = createdAt;
    }

    public static Category create(CategoryKind kind, String name, int displayOrder, Instant now) {
        if (name == null || name.isBlank()) {
            throw new IllegalArgumentException("category name must not be blank");
        }
        return new Category(UUID.randomUUID(), kind, name, displayOrder, CategoryStatus.ACTIVE, now);
    }

    public static Category reconstitute(
            UUID id, CategoryKind kind, String name, int displayOrder, CategoryStatus status, Instant createdAt) {
        return new Category(id, kind, name, displayOrder, status, createdAt);
    }

    public void rename(String newName) {
        if (newName == null || newName.isBlank()) {
            throw new IllegalArgumentException("category name must not be blank");
        }
        this.name = newName;
    }

    public void reorder(int newDisplayOrder) {
        this.displayOrder = newDisplayOrder;
    }

    public void deprecate() {
        if (status != CategoryStatus.ACTIVE) {
            throw new IllegalStateException("cannot deprecate a category with status " + status);
        }
        status = CategoryStatus.DEPRECATED;
    }

    public void reactivate() {
        if (status != CategoryStatus.DEPRECATED) {
            throw new IllegalStateException("cannot reactivate a category with status " + status);
        }
        status = CategoryStatus.ACTIVE;
    }

    public UUID id() {
        return id;
    }

    public CategoryKind kind() {
        return kind;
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
}
