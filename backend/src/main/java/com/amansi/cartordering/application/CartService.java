package com.amansi.cartordering.application;

import com.amansi.cartordering.application.CartView.LineView;
import com.amansi.cartordering.application.CartView.LocationSummary;
import com.amansi.cartordering.application.CartView.OptionView;
import com.amansi.cartordering.domain.Cart;
import com.amansi.cartordering.domain.CartLine;
import com.amansi.cartordering.domain.ProductSpec;
import com.amansi.cartordering.domain.ProductSpec.OptionGroupSpec;
import com.amansi.cartordering.domain.ProductSpec.OptionSpec;
import com.amansi.catalog.application.StorefrontMenuQueryService;
import com.amansi.catalog.application.StorefrontMenuQueryService.PublicMenu;
import com.amansi.catalog.application.StorefrontMenuQueryService.PublicOption;
import com.amansi.catalog.application.StorefrontMenuQueryService.PublicProduct;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.vendormanagement.application.StorefrontLocationQueryService;
import com.amansi.vendormanagement.application.StorefrontLocationQueryService.PublicLocation;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import java.util.stream.Stream;

@Service
public class CartService {

    private final CartTransactions transactions;
    private final StorefrontLocationQueryService locations;
    private final StorefrontMenuQueryService menus;

    public CartService(
            CartTransactions transactions, StorefrontLocationQueryService locations, StorefrontMenuQueryService menus) {
        this.transactions = transactions;
        this.locations = locations;
        this.menus = menus;
    }

    public CartView addItem(UUID customerId, UUID locationId, UUID productId, List<UUID> optionIds, int quantity) {
        var location = locations.find(locationId, null)
            .orElseThrow(() -> new ResourceNotFoundException("location not found"));
        if (!location.canOrder()) {
            throw new DomainException("the restaurant cannot take orders now: " + location.cannotOrderReason());
        }
        var product = productsOf(menus.menuOf(location.businessId())).get(productId);
        if (product == null) {
            throw new ResourceNotFoundException("product not found");
        }
        transactions.add(customerId, location.businessId(), locationId, specOf(product), optionIds, quantity);
        return view(customerId);
    }

    public CartView view(UUID customerId) {
        return transactions.findActive(customerId).map(this::assemble).orElseGet(CartView::empty);
    }

    public CartView changeQuantity(UUID customerId, UUID lineId, int quantity) {
        transactions.changeQuantity(customerId, lineId, quantity);
        return view(customerId);
    }

    public CartView removeLine(UUID customerId, UUID lineId) {
        transactions.removeLine(customerId, lineId);
        return view(customerId);
    }

    public void clear(UUID customerId) {
        transactions.clear(customerId);
    }

    private CartView assemble(Cart cart) {
        var location = locations.find(cart.locationId(), null);
        var products = productsOf(menus.menuOf(cart.businessId()));
        var lines = cart.lines().stream().map(line -> lineView(line, products)).toList();
        var subtotal = lines.stream()
            .filter(LineView::available)
            .map(LineView::lineTotal)
            .reduce(Money.zero(CurrencyCode.XOF), Money::add);
        var reason = cannotOrderReason(location, lines);
        return new CartView(location.map(CartService::summaryOf).orElse(null), lines, subtotal, reason == null, reason);
    }

    private static LineView lineView(CartLine line, Map<UUID, PublicProduct> products) {
        var product = products.get(line.productId());
        Map<UUID, PublicOption> options = new HashMap<>();
        if (product != null) {
            product.optionGroups().forEach(group -> group.options().forEach(option -> options.put(option.id(), option)));
        }
        var available = product != null && options.keySet().containsAll(line.optionIds());
        var optionViews = line.optionIds().stream()
            .map(id -> new OptionView(id, options.containsKey(id) ? options.get(id).name() : null))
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

    private static @Nullable String cannotOrderReason(Optional<PublicLocation> location, List<LineView> lines) {
        if (location.isEmpty()) {
            return "RESTAURANT_UNAVAILABLE";
        }
        if (!location.get().canOrder()) {
            return location.get().cannotOrderReason();
        }
        return lines.stream().anyMatch(line -> !line.available()) ? "UNAVAILABLE_ITEMS" : null;
    }

    private static LocationSummary summaryOf(PublicLocation location) {
        return new LocationSummary(location.id(), location.name(), location.businessDisplayName());
    }

    private static Map<UUID, PublicProduct> productsOf(PublicMenu menu) {
        var products = new HashMap<UUID, PublicProduct>();
        Stream.concat(
                menu.menuGroups().stream().flatMap(group -> group.products().stream()),
                menu.uncategorized().stream())
            .forEach(product -> products.put(product.id(), product));
        return products;
    }

    private static ProductSpec specOf(PublicProduct product) {
        return new ProductSpec(
            product.id(), product.price(),
            product.optionGroups().stream()
                .map(group -> new OptionGroupSpec(
                    group.id(), group.required(), group.minSelections(), group.maxSelections(),
                    group.options().stream().map(option -> new OptionSpec(option.id(), option.priceDelta())).toList()))
                .toList());
    }
}
