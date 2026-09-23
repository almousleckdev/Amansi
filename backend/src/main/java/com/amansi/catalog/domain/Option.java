package com.amansi.catalog.domain;

import com.amansi.sharedkernel.Money;

import java.util.UUID;

public class Option {

    private final UUID id;
    private String name;
    private Money priceDelta;
    private int displayOrder;

    private Option(UUID id, String name, Money priceDelta, int displayOrder) {
        this.id = id;
        this.name = name;
        this.priceDelta = priceDelta;
        this.displayOrder = displayOrder;
    }

    public static Option create(String name, Money priceDelta, int displayOrder) {
        validateName(name);
        return new Option(UUID.randomUUID(), name, priceDelta, displayOrder);
    }

    public static Option reconstitute(UUID id, String name, Money priceDelta, int displayOrder) {
        return new Option(id, name, priceDelta, displayOrder);
    }

    private static void validateName(String name) {
        if (name == null || name.isBlank()) {
            throw new IllegalArgumentException("option name must not be blank");
        }
    }

    public void rename(String newName) {
        validateName(newName);
        this.name = newName;
    }

    public void changePriceDelta(Money newPriceDelta) {
        this.priceDelta = newPriceDelta;
    }

    public void reorder(int newDisplayOrder) {
        this.displayOrder = newDisplayOrder;
    }

    public UUID id() {
        return id;
    }

    public String name() {
        return name;
    }

    public Money priceDelta() {
        return priceDelta;
    }

    public int displayOrder() {
        return displayOrder;
    }
}
