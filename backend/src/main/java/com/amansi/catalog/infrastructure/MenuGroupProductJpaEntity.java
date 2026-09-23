package com.amansi.catalog.infrastructure;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

import java.util.UUID;

@Entity
@Table(name = "menu_group_product", schema = "catalog")
public class MenuGroupProductJpaEntity {

    @Id
    private UUID id;

    @Column(name = "business_id", nullable = false)
    private UUID businessId;

    @ManyToOne(optional = false)
    private MenuGroupJpaEntity menuGroup;

    @Column(name = "product_id", nullable = false)
    private UUID productId;

    protected MenuGroupProductJpaEntity() {
    }

    public MenuGroupProductJpaEntity(UUID id, UUID businessId, UUID productId) {
        this.id = id;
        this.businessId = businessId;
        this.productId = productId;
    }

    public UUID getId() { return id; }
    public UUID getBusinessId() { return businessId; }
    public UUID getProductId() { return productId; }

    void setMenuGroup(MenuGroupJpaEntity menuGroup) { this.menuGroup = menuGroup; }
}
