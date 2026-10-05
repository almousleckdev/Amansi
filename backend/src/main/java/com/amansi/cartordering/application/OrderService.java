package com.amansi.cartordering.application;

import com.amansi.addressesgeo.application.AddressQueryService;
import com.amansi.cartordering.application.CartView.LineView;
import com.amansi.cartordering.domain.Cart;
import com.amansi.cartordering.domain.DeliveryAddress;
import com.amansi.cartordering.domain.Order;
import com.amansi.cartordering.domain.OrderDraft;
import com.amansi.cartordering.domain.OrderLine;
import com.amansi.cartordering.domain.OrderLineOption;
import com.amansi.cartordering.domain.OrderPricing;
import com.amansi.cartordering.domain.OrderQuote;
import com.amansi.cartordering.domain.PricingConfig;
import com.amansi.catalog.application.StorefrontMenuQueryService;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.application.StorefrontLocationQueryService;
import com.amansi.vendormanagement.application.StorefrontLocationQueryService.PublicLocation;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@Service
public class OrderService {

    private record Priced(
        Cart cart, DeliveryAddress delivery, Optional<PublicLocation> location, List<LineView> lines,
        OrderQuote quote, @Nullable String reason) {
    }

    private final CartTransactions cartTransactions;
    private final OrderTransactions transactions;
    private final StorefrontLocationQueryService locations;
    private final StorefrontMenuQueryService menus;
    private final AddressQueryService addresses;
    private final PricingConfig pricing;

    public OrderService(
            CartTransactions cartTransactions, OrderTransactions transactions, StorefrontLocationQueryService locations,
            StorefrontMenuQueryService menus, AddressQueryService addresses, PricingConfig pricing) {
        this.cartTransactions = cartTransactions;
        this.transactions = transactions;
        this.locations = locations;
        this.menus = menus;
        this.addresses = addresses;
        this.pricing = pricing;
    }

    public CheckoutQuote quote(UUID customerId, DeliveryChoice choice) {
        var delivery = resolve(customerId, choice);
        return price(customerId, delivery)
            .map(priced -> new CheckoutQuote(
                priced.quote().subtotal(), priced.quote().deliveryFee(), priced.quote().commission(),
                priced.quote().total(), priced.quote().distanceMeters(), priced.reason() == null, priced.reason()))
            .orElseGet(() -> CheckoutQuote.unavailable("EMPTY_CART"));
    }

    public Order place(UUID customerId, DeliveryChoice choice, Money expectedTotal) {
        var delivery = resolve(customerId, choice);
        var priced = price(customerId, delivery)
            .orElseThrow(() -> new DomainException("cannot place the order: EMPTY_CART"));
        if (priced.reason() != null) {
            throw new DomainException("cannot place the order: " + priced.reason());
        }
        var quote = priced.quote();
        if (!quote.total().equals(expectedTotal)) {
            throw new ConflictException("the total has changed", "TOTAL_CHANGED", Map.of(
                "subtotal", quote.subtotal().amountMinorUnits(),
                "deliveryFee", quote.deliveryFee().amountMinorUnits(),
                "commission", quote.commission().amountMinorUnits(),
                "total", quote.total().amountMinorUnits(),
                "currency", quote.total().currency().name()));
        }
        var location = priced.location().orElseThrow();
        var draft = new OrderDraft(
            customerId, priced.cart().businessId(), priced.cart().locationId(), location.businessDisplayName(),
            location.name(), delivery, quote, orderLinesOf(priced.lines()), location.businessLogoUrl());
        return transactions.place(customerId, priced.cart().id(), priced.cart().updatedAt(), draft);
    }

    public Page<Order> list(UUID customerId, PageRequest pageRequest) {
        return transactions.list(customerId, pageRequest);
    }

    public Order get(UUID customerId, UUID orderId) {
        return transactions.get(customerId, orderId);
    }

    public Optional<PublicLocation> restaurantOf(Order order) {
        return locations.find(order.locationId(), null);
    }

    public Order cancel(UUID customerId, UUID orderId) {
        return transactions.cancel(customerId, orderId);
    }

    private DeliveryAddress resolve(UUID customerId, DeliveryChoice choice) {
        requireContact(choice);
        if (choice.addressId() != null) {
            if (choice.latitude() != null || choice.longitude() != null || choice.landmark() != null
                    || choice.label() != null || choice.street() != null
                    || choice.neighborhood() != null || choice.city() != null || choice.buildingDetails() != null) {
                throw new IllegalArgumentException("give either a saved address or a delivery pin, not both");
            }
            var saved = addresses.find(customerId, choice.addressId())
                .orElseThrow(() -> new ResourceNotFoundException("address not found"));
            return new DeliveryAddress(
                GeoPoint.of(saved.latitude(), saved.longitude()), saved.landmark(), saved.label(),
                choice.deliveryNote() != null ? choice.deliveryNote() : saved.deliveryNote(),
                choice.recipientName(), choice.recipientPhone(), saved.street(), saved.neighborhood(), saved.city(),
                saved.buildingDetails());
        }
        if (choice.latitude() == null || choice.longitude() == null || choice.landmark() == null) {
            throw new IllegalArgumentException("give a saved address or a delivery pin with a landmark");
        }
        return new DeliveryAddress(
            GeoPoint.of(choice.latitude(), choice.longitude()), choice.landmark(), choice.label(), choice.deliveryNote(),
            choice.recipientName(), choice.recipientPhone(), choice.street(), choice.neighborhood(), choice.city(),
            choice.buildingDetails());
    }

    private static void requireContact(DeliveryChoice choice) {
        if (choice.recipientName() == null || choice.recipientName().isBlank()) {
            throw new IllegalArgumentException("a recipient name is required");
        }
        if (choice.recipientPhone() == null || choice.recipientPhone().isBlank()) {
            throw new IllegalArgumentException("a recipient phone number is required");
        }
    }

    private Optional<Priced> price(UUID customerId, DeliveryAddress delivery) {
        return cartTransactions.findActive(customerId).map(cart -> {
            var location = locations.find(cart.locationId(), delivery.pin());
            var products = menus.menuOf(cart.businessId()).productsById();
            var lines = cart.lines().stream().map(line -> CartPricing.lineView(line, products)).toList();
            var subtotal = lines.stream()
                .filter(LineView::available)
                .map(LineView::lineTotal)
                .reduce(Money.zero(CurrencyCode.XOF), Money::add);
            var distance = location.map(found -> {
                if (found.distanceMeters() == null) {
                    throw new IllegalStateException("the location distance is missing for a priced delivery");
                }
                return found.distanceMeters();
            }).orElse(0.0);
            var quote = OrderPricing.quote(subtotal, distance, pricing);
            return new Priced(cart, delivery, location, lines, quote, CartPricing.reasonFor(location, lines, products));
        });
    }

    private static List<OrderLine> orderLinesOf(List<LineView> lines) {
        return lines.stream()
            .map(line -> OrderLine.of(
                line.productId(), line.productName(), line.currentUnitPrice(), line.quantity(),
                line.options().stream()
                    .map(option -> new OrderLineOption(option.id(), option.name(), option.priceDelta()))
                    .toList(),
                line.imageUrl()))
            .toList();
    }
}
