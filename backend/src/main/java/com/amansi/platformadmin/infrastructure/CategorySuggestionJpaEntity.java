package com.amansi.platformadmin.infrastructure;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "category_suggestion", schema = "platformadmin")
public class CategorySuggestionJpaEntity {

    @Id
    private UUID id;

    @Column(name = "kind", nullable = false)
    private String kind;

    @Column(name = "suggested_name", nullable = false)
    private String suggestedName;

    @Column(name = "business_id", nullable = false)
    private UUID businessId;

    @Column(name = "status", nullable = false)
    private String status;

    @Column(name = "resulting_category_id")
    private UUID resultingCategoryId;

    @Column(name = "review_note")
    private String reviewNote;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    @Column(name = "reviewed_at")
    private Instant reviewedAt;

    protected CategorySuggestionJpaEntity() {
    }

    public CategorySuggestionJpaEntity(
            UUID id, String kind, String suggestedName, UUID businessId, String status, UUID resultingCategoryId,
            String reviewNote, Instant createdAt, Instant reviewedAt) {
        this.id = id;
        this.kind = kind;
        this.suggestedName = suggestedName;
        this.businessId = businessId;
        this.status = status;
        this.resultingCategoryId = resultingCategoryId;
        this.reviewNote = reviewNote;
        this.createdAt = createdAt;
        this.reviewedAt = reviewedAt;
    }

    public UUID getId() { return id; }
    public String getKind() { return kind; }
    public String getSuggestedName() { return suggestedName; }
    public UUID getBusinessId() { return businessId; }
    public String getStatus() { return status; }
    public UUID getResultingCategoryId() { return resultingCategoryId; }
    public String getReviewNote() { return reviewNote; }
    public Instant getCreatedAt() { return createdAt; }
    public Instant getReviewedAt() { return reviewedAt; }

    public void applyReview(String status, UUID resultingCategoryId, String reviewNote, Instant reviewedAt) {
        this.status = status;
        this.resultingCategoryId = resultingCategoryId;
        this.reviewNote = reviewNote;
        this.reviewedAt = reviewedAt;
    }
}
