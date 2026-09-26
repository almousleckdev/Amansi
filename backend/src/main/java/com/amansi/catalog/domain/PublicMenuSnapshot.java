package com.amansi.catalog.domain;

import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

import java.util.List;
import java.util.UUID;

public record PublicMenuSnapshot(List<PublicMenuGroupSnapshot> menuGroups, List<PublicProductSnapshot> uncategorized) {

    public record PublicMenuGroupSnapshot(UUID id, String name, List<PublicProductSnapshot> products) {
    }

    public record PublicProductSnapshot(
        UUID id, String name, @Nullable String description, Money price, UUID categoryId,
        List<String> imageUrls, List<PublicOptionGroupSnapshot> optionGroups) {
    }

    public record PublicOptionGroupSnapshot(
        UUID id, String name, boolean required, int minSelections, int maxSelections,
        List<PublicOptionSnapshot> options) {
    }

    public record PublicOptionSnapshot(UUID id, String name, Money priceDelta) {
    }
}
