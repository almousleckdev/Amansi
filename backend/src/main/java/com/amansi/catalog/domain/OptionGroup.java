package com.amansi.catalog.domain;

import com.amansi.platform.api.DomainException;

import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

public class OptionGroup {

    private final UUID id;
    private String name;
    private boolean required;
    private int minSelections;
    private int maxSelections;
    private int displayOrder;
    private final List<Option> options = new ArrayList<>();

    private OptionGroup(UUID id, String name, boolean required, int minSelections, int maxSelections, int displayOrder) {
        this.id = id;
        this.name = name;
        this.required = required;
        this.minSelections = minSelections;
        this.maxSelections = maxSelections;
        this.displayOrder = displayOrder;
    }

    public static OptionGroup create(String name, boolean required, int minSelections, int maxSelections, int displayOrder) {
        validate(name, required, minSelections, maxSelections);
        return new OptionGroup(UUID.randomUUID(), name, required, minSelections, maxSelections, displayOrder);
    }

    public static OptionGroup reconstitute(
            UUID id, String name, boolean required, int minSelections, int maxSelections, int displayOrder,
            List<Option> options) {
        var group = new OptionGroup(id, name, required, minSelections, maxSelections, displayOrder);
        group.options.addAll(options);
        return group;
    }

    private static void validate(String name, boolean required, int minSelections, int maxSelections) {
        if (name == null || name.isBlank()) {
            throw new IllegalArgumentException("option group name must not be blank");
        }
        if (minSelections < 0) {
            throw new IllegalArgumentException("minSelections must not be negative");
        }
        if (maxSelections < minSelections) {
            throw new IllegalArgumentException("maxSelections must be >= minSelections");
        }
        if (required && maxSelections < 1) {
            throw new IllegalArgumentException("a required option group must allow at least one selection");
        }
    }

    public void rename(String newName) {
        if (newName == null || newName.isBlank()) {
            throw new IllegalArgumentException("option group name must not be blank");
        }
        this.name = newName;
    }

    public void changeSelectionRule(boolean newRequired, int newMinSelections, int newMaxSelections) {
        validate(name, newRequired, newMinSelections, newMaxSelections);
        this.required = newRequired;
        this.minSelections = newMinSelections;
        this.maxSelections = newMaxSelections;
    }

    public void reorder(int newDisplayOrder) {
        this.displayOrder = newDisplayOrder;
    }

    public void addOption(Option option) {
        options.add(option);
    }

    public void removeOption(UUID optionId) {
        boolean removed = options.removeIf(option -> option.id().equals(optionId));
        if (!removed) {
            throw new DomainException("option not found in group: " + optionId);
        }
    }

    public UUID id() {
        return id;
    }

    public String name() {
        return name;
    }

    public boolean required() {
        return required;
    }

    public int minSelections() {
        return minSelections;
    }

    public int maxSelections() {
        return maxSelections;
    }

    public int displayOrder() {
        return displayOrder;
    }

    public List<Option> options() {
        return List.copyOf(options);
    }
}
