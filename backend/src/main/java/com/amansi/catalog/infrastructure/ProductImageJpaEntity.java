package com.amansi.catalog.infrastructure;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

import java.util.UUID;

@Entity
@Table(name = "product_image", schema = "catalog")
public class ProductImageJpaEntity {

    @Id
    private UUID id;

    @Column(name = "business_id", nullable = false)
    private UUID businessId;

    @ManyToOne(optional = false)
    private ProductJpaEntity product;

    @Column(name = "url", nullable = false)
    private String url;

    @Column(name = "position", nullable = false)
    private int position;

    protected ProductImageJpaEntity() {
    }

    public ProductImageJpaEntity(UUID id, UUID businessId, String url, int position) {
        this.id = id;
        this.businessId = businessId;
        this.url = url;
        this.position = position;
    }

    public UUID getId() { return id; }
    public UUID getBusinessId() { return businessId; }
    public String getUrl() { return url; }
    public int getPosition() { return position; }

    void setProduct(ProductJpaEntity product) { this.product = product; }
}
