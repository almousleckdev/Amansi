package com.amansi.cartordering.application;

import com.amansi.cartordering.application.CartView.LineView;
import com.amansi.cartordering.application.CartView.LocationSummary;
import com.amansi.cartordering.domain.Cart;
import com.amansi.catalog.application.StorefrontMenuQueryService;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.vendormanagement.application.StorefrontLocationQueryService;
import com.amansi.vendormanagement.application.StorefrontLocationQueryService.PublicLocation;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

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
        var product = CartPricing.productsOf(menus.menuOf(location.businessId())).get(productId);
        if (product == null) {
            throw new ResourceNotFoundException("product not found");
        }
        transactions.add(customerId, location.businessId(), locationId, CartPricing.specOf(product), optionIds, quantity);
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
        var products = CartPricing.productsOf(menus.menuOf(cart.businessId()));
        var lines = cart.lines().stream().map(line -> CartPricing.lineView(line, products)).toList();
        var subtotal = lines.stream()
            .filter(LineView::available)
            .map(LineView::lineTotal)
            .reduce(Money.zero(CurrencyCode.XOF), Money::add);
        var reason = cannotOrderReason(location, lines);
        return new CartView(location.map(CartService::summaryOf).orElse(null), lines, subtotal, reason == null, reason);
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
}
