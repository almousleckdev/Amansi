package com.amansi.catalog.infrastructure;

import jakarta.persistence.CascadeType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.Id;
import jakarta.persistence.OneToMany;
import jakarta.persistence.OrderBy;
import jakarta.persistence.Table;

import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@Entity
@Table(name = "product", schema = "catalog")
public class ProductJpaEntity {

    @Id
    private UUID id;

    @Column(name = "business_id", nullable = false)
    private UUID businessId;

    @Column(name = "category_id", nullable = false)
    private UUID categoryId;

    @Column(name = "name", nullable = false)
    private String name;

    @Column(name = "description")
    private String description;

    @Column(name = "base_price_minor_units", nullable = false)
    private long basePriceMinorUnits;

    @Column(name = "base_price_currency", nullable = false)
    private String basePriceCurrency;

    @Column(name = "image_url")
    private String imageUrl;

    @Column(name = "status", nullable = false)
    private String status;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    @OneToMany(mappedBy = "product", cascade = CascadeType.ALL, orphanRemoval = true, fetch = FetchType.EAGER)
    @OrderBy("displayOrder asc")
    private final List<OptionGroupJpaEntity> optionGroups = new ArrayList<>();

    protected ProductJpaEntity() {
    }

    public ProductJpaEntity(
            UUID id, UUID businessId, UUID categoryId, String name, String description,
            long basePriceMinorUnits, String basePriceCurrency, String imageUrl, String status, Instant createdAt) {
        this.id = id;
        this.businessId = businessId;
        this.categoryId = categoryId;
        this.name = name;
        this.description = description;
        this.basePriceMinorUnits = basePriceMinorUnits;
        this.basePriceCurrency = basePriceCurrency;
        this.imageUrl = imageUrl;
        this.status = status;
        this.createdAt = createdAt;
    }

    public UUID getId() { return id; }
    public UUID getBusinessId() { return businessId; }
    public UUID getCategoryId() { return categoryId; }
    public String getName() { return name; }
    public String getDescription() { return description; }
    public long getBasePriceMinorUnits() { return basePriceMinorUnits; }
    public String getBasePriceCurrency() { return basePriceCurrency; }
    public String getImageUrl() { return imageUrl; }
    public String getStatus() { return status; }
    public Instant getCreatedAt() { return createdAt; }
    public List<OptionGroupJpaEntity> getOptionGroups() { return optionGroups; }

    public void setCategoryId(UUID categoryId) { this.categoryId = categoryId; }
    public void setName(String name) { this.name = name; }
    public void setDescription(String description) { this.description = description; }
    public void setBasePriceMinorUnits(long basePriceMinorUnits) { this.basePriceMinorUnits = basePriceMinorUnits; }
    public void setBasePriceCurrency(String basePriceCurrency) { this.basePriceCurrency = basePriceCurrency; }
    public void setImageUrl(String imageUrl) { this.imageUrl = imageUrl; }
    public void setStatus(String status) { this.status = status; }

    public void addOptionGroup(OptionGroupJpaEntity optionGroup) {
        optionGroup.setProduct(this);
        optionGroups.add(optionGroup);
    }

    public void clearOptionGroups() {
        optionGroups.clear();
    }
}
