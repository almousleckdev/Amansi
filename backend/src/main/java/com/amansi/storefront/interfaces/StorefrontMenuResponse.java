package com.amansi.storefront.interfaces;

import com.amansi.catalog.application.StorefrontMenuQueryService.PublicMenuGroup;
import com.amansi.catalog.application.StorefrontMenuQueryService.PublicOption;
import com.amansi.catalog.application.StorefrontMenuQueryService.PublicOptionGroup;
import com.amansi.catalog.application.StorefrontMenuQueryService.PublicProduct;
import com.amansi.sharedkernel.Money;
import com.amansi.storefront.application.StorefrontService.StorefrontMenu;
import org.jspecify.annotations.Nullable;

import java.util.List;
import java.util.UUID;

public record StorefrontMenuResponse(
    StorefrontLocationResponse location, List<MenuGroup> menuGroups, List<Product> uncategorized) {

    public record MenuGroup(UUID id, String name, List<Product> products) {
    }

    public record Product(
        UUID id, String name, @Nullable String description, Price price, Category category,
        List<String> images, List<OptionGroup> optionGroups) {
    }

    public record Category(UUID id, String name) {
    }

    public record OptionGroup(
        UUID id, String name, boolean required, int minSelections, int maxSelections, List<Option> options) {
    }

    public record Option(UUID id, String name, Price priceDelta) {
    }

    public record Price(long amountMinorUnits, String currency) {

        static Price from(Money money) {
            return new Price(money.amountMinorUnits(), money.currency().name());
        }
    }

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

    private static Product productOf(PublicProduct product) {
        return new Product(
            product.id(), product.name(), product.description(), Price.from(product.price()),
            new Category(product.categoryId(), product.categoryName()), product.imageUrls(),
            product.optionGroups().stream().map(StorefrontMenuResponse::optionGroupOf).toList());
    }

    private static OptionGroup optionGroupOf(PublicOptionGroup group) {
        return new OptionGroup(
            group.id(), group.name(), group.required(), group.minSelections(), group.maxSelections(),
            group.options().stream().map(StorefrontMenuResponse::optionOf).toList());
    }

    private static Option optionOf(PublicOption option) {
        return new Option(option.id(), option.name(), Price.from(option.priceDelta()));
    }
}
