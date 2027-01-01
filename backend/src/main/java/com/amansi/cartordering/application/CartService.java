package com.amansi.cartordering.application;

import com.amansi.promotions.application.PricingService;
import com.amansi.promotions.application.PricingRequest;
import com.amansi.catalog.application.PublicMenu;
import com.amansi.cartordering.domain.Cart;
import com.amansi.catalog.application.StorefrontMenuQueryService;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.vendormanagement.application.StorefrontLocationQueryService;
import com.amansi.vendormanagement.application.PublicLocation;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.UUID;

@Service
public class CartService {

    private final CartTransactions transactions;
    private final StorefrontLocationQueryService locations;
    private final StorefrontMenuQueryService menus;
    private final OrderTransactions orders;
    private final PricingService pricing;

    public CartService(
            CartTransactions transactions, StorefrontLocationQueryService locations, StorefrontMenuQueryService menus,
            OrderTransactions orders, PricingService pricing) {
        this.transactions = transactions;
        this.locations = locations;
        this.menus = menus;
        this.orders = orders;
        this.pricing = pricing;
    }

    public CartView addItem(UUID customerId, UUID locationId, UUID productId, List<UUID> optionIds, int quantity) {
        var location = locations.find(locationId, null)
            .orElseThrow(() -> new ResourceNotFoundException("location not found"));
        if (!location.canOrder()) {
            throw new DomainException("the restaurant cannot take orders now: " + location.cannotOrderReason());
        }
        var product = menus.menuOf(location.businessId()).productsById().get(productId);
        if (product == null) {
            throw new ResourceNotFoundException("product not found");
        }
        transactions.add(customerId, location.businessId(), locationId, product.spec(), optionIds, quantity);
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
        var menu = menus.menuOf(cart.businessId());
        var products = menu.productsById();
        var lines = cart.lines().stream().map(line -> CartPricing.lineView(line, products)).toList();
        var subtotal = lines.stream()
            .filter(LineView::available)
            .map(LineView::lineTotal)
            .reduce(Money.zero(CurrencyCode.XOF), Money::add);
        var reason = CartPricing.reasonFor(location, lines, products);
        return new CartView(location.map(CartService::summaryOf).orElse(null), lines, subtotal,
            reason == null ? savingsOn(cart, lines, menu) : Money.zero(CurrencyCode.XOF), reason == null, reason);
    }

    private Money savingsOn(Cart cart, List<LineView> lines, PublicMenu menu) {
        var onFoodAlone = new PricingRequest(
            cart.customerId(), !orders.hasOrdered(cart.customerId()), cart.businessId(), cart.locationId(),
            CartPricing.dishesOf(lines, menu), 0, 0, List.of());
        return Money.of(pricing.price(onFoodAlone).totalDiscount(), CurrencyCode.XOF);
    }

    private static LocationSummary summaryOf(PublicLocation location) {
        return new LocationSummary(location.id(), location.name(), location.businessDisplayName());
    }
}
