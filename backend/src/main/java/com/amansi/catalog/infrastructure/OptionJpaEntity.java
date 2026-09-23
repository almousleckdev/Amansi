package com.amansi.catalog.infrastructure;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

import java.util.UUID;

@Entity
@Table(name = "option", schema = "catalog")
public class OptionJpaEntity {

    @Id
    private UUID id;

    @Column(name = "business_id", nullable = false)
    private UUID businessId;

    @ManyToOne(optional = false)
    private OptionGroupJpaEntity optionGroup;

    @Column(name = "name", nullable = false)
    private String name;

    @Column(name = "price_delta_minor_units", nullable = false)
    private long priceDeltaMinorUnits;

    @Column(name = "price_delta_currency", nullable = false)
    private String priceDeltaCurrency;

    @Column(name = "display_order", nullable = false)
    private int displayOrder;

    protected OptionJpaEntity() {
    }

    public OptionJpaEntity(
            UUID id, UUID businessId, String name, long priceDeltaMinorUnits, String priceDeltaCurrency,
            int displayOrder) {
        this.id = id;
        this.businessId = businessId;
        this.name = name;
        this.priceDeltaMinorUnits = priceDeltaMinorUnits;
        this.priceDeltaCurrency = priceDeltaCurrency;
        this.displayOrder = displayOrder;
    }

    public UUID getId() { return id; }
    public UUID getBusinessId() { return businessId; }
    public String getName() { return name; }
    public long getPriceDeltaMinorUnits() { return priceDeltaMinorUnits; }
    public String getPriceDeltaCurrency() { return priceDeltaCurrency; }
    public int getDisplayOrder() { return displayOrder; }

    void setOptionGroup(OptionGroupJpaEntity optionGroup) { this.optionGroup = optionGroup; }
    public void setName(String name) { this.name = name; }
    public void setPriceDeltaMinorUnits(long priceDeltaMinorUnits) { this.priceDeltaMinorUnits = priceDeltaMinorUnits; }
    public void setPriceDeltaCurrency(String priceDeltaCurrency) { this.priceDeltaCurrency = priceDeltaCurrency; }
    public void setDisplayOrder(int displayOrder) { this.displayOrder = displayOrder; }
}
