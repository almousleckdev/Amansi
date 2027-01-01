package com.amansi.storefront.interfaces;

import java.util.List;
import java.util.UUID;
import org.jspecify.annotations.Nullable;

public record StorefrontMenuProductResponse(
    UUID id, String name, @Nullable String description, StorefrontMenuPriceResponse price, StorefrontMenuCategoryResponse category,
    List<String> images, List<OptionGroup> optionGroups,
    @Nullable DishPromotionPriceResponse promotion, boolean isNew) {
}
