package com.amansi.cartordering.application;

import com.amansi.addressesgeo.application.AddressQueryService;
import com.amansi.cartordering.domain.DeliveryAddress;
import com.amansi.cartordering.domain.Order;
import com.amansi.cartordering.domain.OrderDiscount;
import com.amansi.cartordering.domain.OrderDiscountSource;
import com.amansi.cartordering.domain.OrderDiscountTarget;
import com.amansi.cartordering.domain.OrderDraft;
import com.amansi.cartordering.domain.OrderLine;
import com.amansi.cartordering.domain.OrderLineOption;
import com.amansi.cartordering.domain.OrderPricing;
import com.amansi.cartordering.domain.PricingConfig;
import com.amansi.catalog.application.PublicMenu;
import com.amansi.catalog.application.StorefrontMenuQueryService;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.RequestAlreadyUsedException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.promotions.domain.OrderedDish;
import com.amansi.promotions.domain.PricedOrder;
import com.amansi.promotions.application.PricingRequest;
import com.amansi.promotions.application.PricingService;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.application.StorefrontLocationQueryService;
import com.amansi.vendormanagement.application.PublicLocation;
import org.jspecify.annotations.Nullable;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@Service
public class OrderService {

    private static final String OUTSIDE_DELIVERY_AREA = "OUTSIDE_DELIVERY_AREA";
    private static final String BELOW_MINIMUM_ORDER = "BELOW_MINIMUM_ORDER";
    private static final PricedOrder NO_PROMOTIONS = new PricedOrder(List.of(), List.of(), List.of(), List.of(), 0);

    private final CartTransactions cartTransactions;
    private final OrderTransactions transactions;
    private final StorefrontLocationQueryService locations;
    private final StorefrontMenuQueryService menus;
    private final AddressQueryService addresses;
    private final PricingConfig pricing;
    private final RoadDistanceQuery roadDistance;
    private final ApplicationEventPublisher events;
    private final PricingService promotionPricing;

    public OrderService(
            CartTransactions cartTransactions, OrderTransactions transactions, StorefrontLocationQueryService locations,
            StorefrontMenuQueryService menus, AddressQueryService addresses, PricingConfig pricing,
            RoadDistanceQuery roadDistance, ApplicationEventPublisher events, PricingService promotionPricing) {
        this.events = events;
        this.promotionPricing = promotionPricing;
        this.cartTransactions = cartTransactions;
        this.transactions = transactions;
        this.locations = locations;
        this.menus = menus;
        this.addresses = addresses;
        this.pricing = pricing;
        this.roadDistance = roadDistance;
    }

    public CheckoutQuote quote(UUID customerId, DeliveryChoice choice) {
        return quote(customerId, choice, List.of());
    }

    public CheckoutQuote quote(UUID customerId, DeliveryChoice choice, List<String> couponCodes) {
        var delivery = resolve(customerId, choice);
        return price(customerId, delivery, couponCodes)
            .map(priced -> {
                var currency = priced.quote().subtotal().currency();
                return new CheckoutQuote(
                    priced.quote().subtotal(), priced.quote().deliveryFee(), priced.quote().commission(), priced.quote().discount(),
                    priced.promotions().discounts().stream()
                        .map(discount -> new CheckoutDiscount(discount.source().name(), discount.label(), discount.target().name(), Money.of(discount.amount(), currency)))
                        .toList(),
                    priced.promotions().rejectedCodes().stream()
                        .map(rejected -> new CheckoutRejectedCode(rejected.code(), rejected.reason().name()))
                        .toList(),
                    priced.quote().total(), priced.quote().distanceMeters(), priced.reason() == null, priced.reason(),
                    Money.of(pricing.minimumOrder(), currency));
            })
            .orElseGet(() -> CheckoutQuote.unavailable("EMPTY_CART", Money.of(pricing.minimumOrder(), CurrencyCode.XOF)));
    }

    public Order place(UUID customerId, DeliveryChoice choice, Money expectedTotal) {
        return place(customerId, choice, List.of(), expectedTotal, null);
    }

    public Order place(
            UUID customerId, DeliveryChoice choice, List<String> couponCodes, Money expectedTotal,
            @Nullable UUID requestId) {
        var delivery = resolve(customerId, choice);
        return recorded(customerId, requestId, delivery, expectedTotal).orElseGet(() -> {
            try {
                return placeNew(customerId, delivery, couponCodes, expectedTotal, requestId);
            } catch (DomainException | ConflictException refused) {
                return recorded(customerId, requestId, delivery, expectedTotal).orElseThrow(() -> refused);
            }
        });
    }

    private Optional<Order> recorded(
            UUID customerId, @Nullable UUID requestId, DeliveryAddress delivery, Money expectedTotal) {
        if (requestId == null) {
            return Optional.empty();
        }
        var order = transactions.findByRequestId(customerId, requestId);
        if (order.filter(found -> !found.isFor(delivery, expectedTotal)).isPresent()) {
            throw new RequestAlreadyUsedException();
        }
        return order;
    }

    private Order placeNew(
            UUID customerId, DeliveryAddress delivery, List<String> couponCodes, Money expectedTotal,
            @Nullable UUID requestId) {
        var priced = price(customerId, delivery, couponCodes)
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
                "discount", quote.discount().amountMinorUnits(),
                "total", quote.total().amountMinorUnits(),
                "currency", quote.total().currency().name()));
        }
        var location = priced.location().orElseThrow();
        var draft = new OrderDraft(
            customerId, priced.cart().businessId(), priced.cart().locationId(), location.businessDisplayName(),
            location.name(), delivery, quote, orderLinesOf(priced.lines(), priced.promotions()), location.businessLogoUrl(),
            discountsOf(priced.promotions(), quote.subtotal().currency()));
        return transactions.place(
            customerId, priced.cart().id(), priced.cart().updatedAt(), draft, priced.promotions(), requestId);
    }

    public Page<Order> list(UUID customerId, PageRequest pageRequest) {
        return transactions.list(customerId, false, pageRequest);
    }

    public Page<Order> listIncludingRemoved(UUID customerId, PageRequest pageRequest) {
        return transactions.list(customerId, true, pageRequest);
    }

    public void removeFromHistory(UUID customerId, UUID orderId) {
        transactions.removeFromHistory(customerId, orderId);
    }

    public Order get(UUID customerId, UUID orderId) {
        return transactions.get(customerId, orderId);
    }

    public Optional<PublicLocation> restaurantOf(Order order) {
        return locations.find(order.locationId(), null);
    }

    public Order requestExpedite(UUID customerId, UUID orderId) {
        return transactions.requestExpedite(customerId, orderId);
    }

    public Order changeDeliveryDetails(UUID customerId, UUID orderId, DropoffDetailsChange details) {
        return transactions.changeDeliveryDetails(customerId, orderId, details);
    }

    @Transactional
    public Order cancel(UUID customerId, UUID orderId, String reason) {
        var order = transactions.cancel(customerId, orderId, reason);
        events.publishEvent(new OrderCancelledByCustomer(order.businessId(), orderId, order.reference(), reason));
        events.publishEvent(new OrderProgressed(orderId));
        return order;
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

    private Optional<OrderServicePriced> price(UUID customerId, DeliveryAddress delivery, List<String> couponCodes) {
        return cartTransactions.findActive(customerId).map(cart -> {
            var location = locations.find(cart.locationId(), delivery.pin());
            var menu = menus.menuOf(cart.businessId());
            var products = menu.productsById();
            var lines = cart.lines().stream().map(line -> CartPricing.lineView(line, products)).toList();
            var subtotal = lines.stream()
                .filter(LineView::available)
                .map(LineView::lineTotal)
                .reduce(Money.zero(CurrencyCode.XOF), Money::add);
            var distance = location.map(found -> deliveryDistance(found, delivery)).orElse(0.0);
            var deliverableQuote = OrderPricing.quote(subtotal, distance, pricing);
            var quote = deliverableQuote.orElseGet(() -> OrderPricing.undeliverable(subtotal, distance, pricing));
            var reason = CartPricing.reasonFor(location, lines, products);
            if (reason == null && deliverableQuote.isEmpty()) {
                reason = OUTSIDE_DELIVERY_AREA;
            }
            if (reason == null && !OrderPricing.meetsMinimum(subtotal, pricing)) {
                reason = BELOW_MINIMUM_ORDER;
            }
            if (reason != null) {
                return new OrderServicePriced(cart, delivery, location, lines, quote, NO_PROMOTIONS, reason);
            }
            var promotions = promotionPricing.price(new PricingRequest(
                customerId, !transactions.hasOrdered(customerId), cart.businessId(), cart.locationId(), dishesOf(lines, menu),
                quote.deliveryFee().amountMinorUnits(), quote.commission().amountMinorUnits(), couponCodes));
            var discounted = quote.withDiscount(Money.of(promotions.totalDiscount(), quote.subtotal().currency()));
            return new OrderServicePriced(cart, delivery, location, lines, discounted, promotions, null);
        });
    }

    private double deliveryDistance(PublicLocation found, DeliveryAddress delivery) {
        if (found.distanceMeters() == null) {
            throw new IllegalStateException("the location distance is missing for a priced delivery");
        }
        var restaurantPin = GeoPoint.of(found.latitude(), found.longitude());
        return roadDistance.metersBetween(restaurantPin, delivery.pin()).stream()
            .mapToDouble(meters -> meters)
            .findFirst()
            .orElse(found.distanceMeters());
    }

    private static List<OrderDiscount> discountsOf(PricedOrder promotions, CurrencyCode currency) {
        return promotions.discounts().stream()
            .map(discount -> new OrderDiscount(
                OrderDiscountSource.valueOf(discount.source().name()), discount.sourceId(), discount.label(),
                OrderDiscountTarget.valueOf(discount.target().name()), Money.of(discount.amount(), currency),
                Money.of(discount.platformFunded(), currency), Money.of(discount.vendorFunded(), currency)))
            .toList();
    }

    private static List<OrderedDish> dishesOf(List<LineView> lines, PublicMenu menu) {
        return lines.stream()
            .map(line -> new OrderedDish(
                line.productId(), menu.groupIdsOf(line.productId()), line.quantity(), line.currentUnitPrice().amountMinorUnits()))
            .toList();
    }

    private static List<OrderLine> orderLinesOf(List<LineView> lines, PricedOrder promotions) {
        var orderLines = new ArrayList<>(lines.stream().map(OrderService::orderLineOf).toList());
        promotions.lineDiscounts().forEach(discount -> orderLines.set(
            discount.line(), orderLines.get(discount.line()).discountedBy(discount.promotionId(), discount.amount())));
        return orderLines;
    }

    private static OrderLine orderLineOf(LineView line) {
        return OrderLine.of(
            line.productId(), line.productName(), line.currentUnitPrice(), line.quantity(),
            line.options().stream()
                .map(option -> new OrderLineOption(option.id(), option.name(), option.priceDelta()))
                .toList(),
            line.imageUrl());
    }
}
