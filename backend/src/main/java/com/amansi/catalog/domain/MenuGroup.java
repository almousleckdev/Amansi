package com.amansi.catalog.domain;

import com.amansi.platform.api.DomainException;
import com.amansi.sharedkernel.TenantId;

import java.time.Instant;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

public class MenuGroup {

    private final UUID id;
    private final TenantId businessId;
    private String name;
    private int displayOrder;
    private final Set<UUID> productIds = new LinkedHashSet<>();
    private final Instant createdAt;

    private MenuGroup(UUID id, TenantId businessId, String name, int displayOrder, Instant createdAt) {
        this.id = id;
        this.businessId = businessId;
        this.name = name;
        this.displayOrder = displayOrder;
        this.createdAt = createdAt;
    }

    public static MenuGroup create(TenantId businessId, String name, int displayOrder, Instant now) {
        validateName(name);
        return new MenuGroup(UUID.randomUUID(), businessId, name, displayOrder, now);
    }

    public static MenuGroup reconstitute(UUID id, TenantId businessId, String name, int displayOrder, Set<UUID> productIds, Instant createdAt) {
        var menuGroup = new MenuGroup(id, businessId, name, displayOrder, createdAt);
        menuGroup.productIds.addAll(productIds);
        return menuGroup;
    }

    private static void validateName(String name) {
        if (name == null || name.isBlank()) {
            throw new IllegalArgumentException("menu group name must not be blank");
        }
    }

    public static Set<UUID> idsOfThoseWith(UUID productId, List<MenuGroup> groups) {
        return groups.stream().filter(group -> group.productIds.contains(productId)).map(MenuGroup::id).collect(Collectors.toUnmodifiableSet());
    }

    public void rename(String newName) {
        validateName(newName);
        this.name = newName;
    }

    public void reorder(int newDisplayOrder) {
        this.displayOrder = newDisplayOrder;
    }

    public void addProduct(UUID productId) {
        productIds.add(productId);
    }

    public void removeProduct(UUID productId) {
        if (!productIds.remove(productId)) {
            throw new DomainException("product not in menu group: " + productId);
        }
    }

    public UUID id() {
        return id;
    }

    public TenantId businessId() {
        return businessId;
    }

    public String name() {
        return name;
    }

    public int displayOrder() {
        return displayOrder;
    }

    public Set<UUID> productIds() {
        return Set.copyOf(productIds);
    }

    public Instant createdAt() {
        return createdAt;
    }
}
