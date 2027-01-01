package com.amansi.cartordering.application;

import com.amansi.promotions.domain.OrderedDish;
import com.amansi.catalog.application.PublicMenu;
import com.amansi.cartordering.domain.CartLine;
import com.amansi.catalog.application.PublicOption;
import com.amansi.catalog.application.PublicProduct;
import com.amansi.sharedkernel.Money;
import com.amansi.vendormanagement.application.PublicLocation;
import org.jspecify.annotations.Nullable;

import java.util.HashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

public final class CartPricing {

    private CartPricing() {
    }

    public static @Nullable String reasonFor(
            Optional<PublicLocation> location, List<LineView> lines, Map<UUID, PublicProduct> products) {
        if (location.isEmpty()) {
            return "RESTAURANT_UNAVAILABLE";
        }
        if (!location.get().canOrder()) {
            return location.get().cannotOrderReason();
        }
        if (lines.stream().anyMatch(line -> !line.available())) {
            return "UNAVAILABLE_ITEMS";
        }
        for (var line : lines) {
            try {
                products.get(line.productId()).spec().unitPriceFor(
                    new LinkedHashSet<>(line.options().stream().map(OptionView::id).toList()));
            } catch (IllegalArgumentException invalid) {
                return "INVALID_OPTIONS";
            }
        }
        return null;
    }

    public static List<OrderedDish> dishesOf(List<LineView> lines, PublicMenu menu) {
        return lines.stream()
            .map(line -> new OrderedDish(
                line.productId(), menu.groupIdsOf(line.productId()), line.quantity(), line.currentUnitPrice().amountMinorUnits(),
                priceWithoutOptions(line)))
            .toList();
    }

    private static long priceWithoutOptions(LineView line) {
        var withOptions = line.currentUnitPrice().amountMinorUnits();
        var options = line.options().stream().mapToLong(option -> option.priceDelta().amountMinorUnits()).sum();
        return Math.min(withOptions, withOptions - options);
    }

    public static LineView lineView(CartLine line, Map<UUID, PublicProduct> products) {
        var product = products.get(line.productId());
        Map<UUID, PublicOption> options = new HashMap<>();
        if (product != null) {
            product.optionGroups().forEach(group -> group.options().forEach(option -> options.put(option.id(), option)));
        }
        var available = product != null && options.keySet().containsAll(line.optionIds());
        var imageUrl = product == null || product.imageUrls().isEmpty() ? null : product.imageUrls().get(0);
        var optionViews = line.optionIds().stream()
            .map(id -> new OptionView(
                id, options.containsKey(id) ? options.get(id).name() : null,
                options.containsKey(id) ? options.get(id).priceDelta() : null))
            .toList();
        if (!available) {
            return new LineView(
                line.id(), line.productId(), product == null ? null : product.name(), imageUrl, optionViews, line.quantity(),
                line.unitPrice(), null, false, null, false);
        }
        var current = line.optionIds().stream()
            .map(id -> options.get(id).priceDelta())
            .reduce(product.price(), Money::add);
        return new LineView(
            line.id(), line.productId(), product.name(), imageUrl, optionViews, line.quantity(), line.unitPrice(), current,
            !current.equals(line.unitPrice()), current.times(line.quantity()), true);
    }
}
