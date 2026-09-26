package com.amansi.cartordering.application;

import com.amansi.cartordering.application.CartView.LineView;
import com.amansi.cartordering.application.CartView.OptionView;
import com.amansi.cartordering.domain.CartLine;
import com.amansi.cartordering.domain.ProductSpec;
import com.amansi.cartordering.domain.ProductSpec.OptionGroupSpec;
import com.amansi.cartordering.domain.ProductSpec.OptionSpec;
import com.amansi.catalog.application.StorefrontMenuQueryService.PublicMenu;
import com.amansi.catalog.application.StorefrontMenuQueryService.PublicOption;
import com.amansi.catalog.application.StorefrontMenuQueryService.PublicProduct;
import com.amansi.sharedkernel.Money;

import java.util.HashMap;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Stream;

public final class CartPricing {

    private CartPricing() {
    }

    public static Map<UUID, PublicProduct> productsOf(PublicMenu menu) {
        var products = new HashMap<UUID, PublicProduct>();
        Stream.concat(
                menu.menuGroups().stream().flatMap(group -> group.products().stream()),
                menu.uncategorized().stream())
            .forEach(product -> products.put(product.id(), product));
        return products;
    }

    public static ProductSpec specOf(PublicProduct product) {
        return new ProductSpec(
            product.id(), product.price(),
            product.optionGroups().stream()
                .map(group -> new OptionGroupSpec(
                    group.id(), group.required(), group.minSelections(), group.maxSelections(),
                    group.options().stream().map(option -> new OptionSpec(option.id(), option.priceDelta())).toList()))
                .toList());
    }

    public static LineView lineView(CartLine line, Map<UUID, PublicProduct> products) {
        var product = products.get(line.productId());
        Map<UUID, PublicOption> options = new HashMap<>();
        if (product != null) {
            product.optionGroups().forEach(group -> group.options().forEach(option -> options.put(option.id(), option)));
        }
        var available = product != null && options.keySet().containsAll(line.optionIds());
        var optionViews = line.optionIds().stream()
            .map(id -> new OptionView(
                id, options.containsKey(id) ? options.get(id).name() : null,
                options.containsKey(id) ? options.get(id).priceDelta() : null))
            .toList();
        if (!available) {
            return new LineView(
                line.id(), line.productId(), product == null ? null : product.name(), optionViews, line.quantity(),
                line.unitPrice(), null, false, null, false);
        }
        var current = line.optionIds().stream()
            .map(id -> options.get(id).priceDelta())
            .reduce(product.price(), Money::add);
        return new LineView(
            line.id(), line.productId(), product.name(), optionViews, line.quantity(), line.unitPrice(), current,
            !current.equals(line.unitPrice()), current.times(line.quantity()), true);
    }
}
