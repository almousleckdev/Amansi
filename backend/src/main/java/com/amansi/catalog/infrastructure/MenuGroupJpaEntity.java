package com.amansi.catalog.infrastructure;

import jakarta.persistence.CascadeType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.Id;
import jakarta.persistence.OneToMany;
import jakarta.persistence.Table;

import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

@Entity
@Table(name = "menu_group", schema = "catalog")
public class MenuGroupJpaEntity {

    @Id
    private UUID id;

    @Column(name = "business_id", nullable = false)
    private UUID businessId;

    @Column(name = "name", nullable = false)
    private String name;

    @Column(name = "display_order", nullable = false)
    private int displayOrder;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    @OneToMany(mappedBy = "menuGroup", cascade = CascadeType.ALL, orphanRemoval = true, fetch = FetchType.EAGER)
    private final List<MenuGroupProductJpaEntity> products = new ArrayList<>();

    protected MenuGroupJpaEntity() {
    }

    public MenuGroupJpaEntity(UUID id, UUID businessId, String name, int displayOrder, Instant createdAt) {
        this.id = id;
        this.businessId = businessId;
        this.name = name;
        this.displayOrder = displayOrder;
        this.createdAt = createdAt;
    }

    public UUID getId() { return id; }
    public UUID getBusinessId() { return businessId; }
    public String getName() { return name; }
    public int getDisplayOrder() { return displayOrder; }
    public Instant getCreatedAt() { return createdAt; }
    public List<MenuGroupProductJpaEntity> getProducts() { return products; }

    public void setName(String name) { this.name = name; }
    public void setDisplayOrder(int displayOrder) { this.displayOrder = displayOrder; }

    public void addProduct(MenuGroupProductJpaEntity product) {
        product.setMenuGroup(this);
        products.add(product);
    }

    public void retainProductsWithIds(Set<UUID> productIdsToKeep) {
        products.removeIf(product -> !productIdsToKeep.contains(product.getProductId()));
    }

    public Set<UUID> productIds() {
        return products.stream().map(MenuGroupProductJpaEntity::getProductId).collect(Collectors.toSet());
    }
}
