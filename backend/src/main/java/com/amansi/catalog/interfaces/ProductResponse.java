package com.amansi.catalog.interfaces;

import com.amansi.catalog.domain.Product;
import org.jspecify.annotations.Nullable;

import java.util.List;
import java.util.UUID;

public record ProductResponse(
    UUID id,
    UUID categoryId,
    String name,
    @Nullable String description,
    MoneyResponse basePrice,
    @Nullable String imageUrl,
    String status,
    List<OptionGroupResponse> optionGroups) {

    public static ProductResponse from(Product product) {
        return new ProductResponse(
            product.id(), product.categoryId(), product.name(), product.description(),
            MoneyResponse.from(product.basePrice()), product.imageUrl(), product.status().name(),
            product.optionGroups().stream().map(OptionGroupResponse::from).toList());
    }
}
