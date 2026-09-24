package com.amansi.platformadmin.infrastructure;

import jakarta.persistence.CollectionTable;
import jakarta.persistence.Column;
import jakarta.persistence.ElementCollection;
import jakarta.persistence.FetchType;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.time.Instant;
import java.util.HashSet;
import java.util.Set;
import java.util.UUID;

@Entity
@Table(name = "category", schema = "platformadmin")
public class CategoryJpaEntity {

    @Id
    private UUID id;

    @Column(name = "kind", nullable = false)
    private String kind;

    @Column(name = "name", nullable = false)
    private String name;

    @Column(name = "display_order", nullable = false)
    private int displayOrder;

    @Column(name = "status", nullable = false)
    private String status;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    @ElementCollection(fetch = FetchType.EAGER)
    @CollectionTable(
        name = "category_recommended_business_type", schema = "platformadmin",
        joinColumns = @JoinColumn(name = "category_id"))
    @Column(name = "business_type", nullable = false)
    private Set<String> recommendedBusinessTypes = new HashSet<>();

    protected CategoryJpaEntity() {
    }

    public CategoryJpaEntity(UUID id, String kind, String name, int displayOrder, String status, Instant createdAt) {
        this.id = id;
        this.kind = kind;
        this.name = name;
        this.displayOrder = displayOrder;
        this.status = status;
        this.createdAt = createdAt;
    }

    public UUID getId() { return id; }
    public String getKind() { return kind; }
    public String getName() { return name; }
    public int getDisplayOrder() { return displayOrder; }
    public String getStatus() { return status; }
    public Instant getCreatedAt() { return createdAt; }

    public Set<String> getRecommendedBusinessTypes() { return recommendedBusinessTypes; }

    public void setRecommendedBusinessTypes(Set<String> types) {
        recommendedBusinessTypes.clear();
        recommendedBusinessTypes.addAll(types);
    }

    public void setName(String name) { this.name = name; }
    public void setDisplayOrder(int displayOrder) { this.displayOrder = displayOrder; }
    public void setStatus(String status) { this.status = status; }
}
