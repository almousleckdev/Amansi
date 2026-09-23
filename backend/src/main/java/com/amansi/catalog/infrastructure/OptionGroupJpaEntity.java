package com.amansi.catalog.infrastructure;

import jakarta.persistence.CascadeType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.Id;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.OneToMany;
import jakarta.persistence.OrderBy;
import jakarta.persistence.Table;

import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@Entity
@Table(name = "option_group", schema = "catalog")
public class OptionGroupJpaEntity {

    @Id
    private UUID id;

    @Column(name = "business_id", nullable = false)
    private UUID businessId;

    @ManyToOne(optional = false)
    private ProductJpaEntity product;

    @Column(name = "name", nullable = false)
    private String name;

    @Column(name = "required", nullable = false)
    private boolean required;

    @Column(name = "min_selections", nullable = false)
    private int minSelections;

    @Column(name = "max_selections", nullable = false)
    private int maxSelections;

    @Column(name = "display_order", nullable = false)
    private int displayOrder;

    @OneToMany(mappedBy = "optionGroup", cascade = CascadeType.ALL, orphanRemoval = true, fetch = FetchType.EAGER)
    @OrderBy("displayOrder asc")
    private final List<OptionJpaEntity> options = new ArrayList<>();

    protected OptionGroupJpaEntity() {
    }

    public OptionGroupJpaEntity(
            UUID id, UUID businessId, String name, boolean required, int minSelections, int maxSelections,
            int displayOrder) {
        this.id = id;
        this.businessId = businessId;
        this.name = name;
        this.required = required;
        this.minSelections = minSelections;
        this.maxSelections = maxSelections;
        this.displayOrder = displayOrder;
    }

    public UUID getId() { return id; }
    public UUID getBusinessId() { return businessId; }
    public String getName() { return name; }
    public boolean isRequired() { return required; }
    public int getMinSelections() { return minSelections; }
    public int getMaxSelections() { return maxSelections; }
    public int getDisplayOrder() { return displayOrder; }
    public List<OptionJpaEntity> getOptions() { return options; }

    void setProduct(ProductJpaEntity product) { this.product = product; }
    public void setName(String name) { this.name = name; }
    public void setRequired(boolean required) { this.required = required; }
    public void setMinSelections(int minSelections) { this.minSelections = minSelections; }
    public void setMaxSelections(int maxSelections) { this.maxSelections = maxSelections; }
    public void setDisplayOrder(int displayOrder) { this.displayOrder = displayOrder; }

    public void addOption(OptionJpaEntity option) {
        option.setOptionGroup(this);
        options.add(option);
    }

    public void clearOptions() {
        options.clear();
    }
}
