package com.amansi.storefront.interfaces;

import com.amansi.catalog.application.PublicMenuGroup;
import com.amansi.catalog.application.PublicOption;
import com.amansi.catalog.application.PublicOptionGroup;
import com.amansi.catalog.application.PublicProduct;
import com.amansi.storefront.application.StorefrontMenu;

import java.util.List;

public record StorefrontMenuResponse(
    StorefrontLocationResponse location, List<MenuGroup> menuGroups, List<StorefrontMenuProductResponse> uncategorized) {

    public static StorefrontMenuResponse from(StorefrontMenu storefrontMenu) {
        var menu = storefrontMenu.menu();
        return new StorefrontMenuResponse(
            StorefrontLocationResponse.from(storefrontMenu.location()),
            menu.menuGroups().stream().map(StorefrontMenuResponse::groupOf).toList(),
            menu.uncategorized().stream().map(StorefrontMenuResponse::productOf).toList());
    }

    private static MenuGroup groupOf(PublicMenuGroup group) {
        return new MenuGroup(group.id(), group.name(), group.products().stream().map(StorefrontMenuResponse::productOf).toList());
    }

    private static StorefrontMenuProductResponse productOf(PublicProduct product) {
        return new StorefrontMenuProductResponse(
            product.id(), product.name(), product.description(), StorefrontMenuPriceResponse.from(product.price()),
            new StorefrontMenuCategoryResponse(product.categoryId(), product.categoryName()), product.imageUrls(),
            product.optionGroups().stream().map(StorefrontMenuResponse::optionGroupOf).toList());
    }

    private static OptionGroup optionGroupOf(PublicOptionGroup group) {
        return new OptionGroup(
            group.id(), group.name(), group.required(), group.minSelections(), group.maxSelections(),
            group.options().stream().map(StorefrontMenuResponse::optionOf).toList());
    }

    private static StorefrontMenuOptionResponse optionOf(PublicOption option) {
        return new StorefrontMenuOptionResponse(option.id(), option.name(), StorefrontMenuPriceResponse.from(option.priceDelta()));
    }
}
