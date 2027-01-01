package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.CartRepository;
import com.amansi.cartordering.domain.Order;
import com.amansi.cartordering.domain.OrderDraft;
import com.amansi.cartordering.domain.OrderReference;
import com.amansi.cartordering.domain.OrderRepository;
import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.customeridentity.application.CustomerScoped;
import com.amansi.promotions.application.PromotionUsageService;
import com.amansi.promotions.domain.PricedOrder;
import com.amansi.promotions.domain.PromotedOrder;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import java.util.random.RandomGenerator;

@Service
public class OrderTransactions {

    private static final int MAX_REFERENCE_ATTEMPTS = 5;

    private final CartRepository carts;
    private final OrderRepository orders;
    private final Clock clock;
    private final RandomGenerator random;
    private final DeliveryWithdrawal deliveries;
    private final DeliveryDropoffSync deliveryDropoff;
    private final PromotionUsageService usage;

    public OrderTransactions(
            CartRepository carts, OrderRepository orders, Clock clock, RandomGenerator random,
            DeliveryWithdrawal deliveries, DeliveryDropoffSync deliveryDropoff, PromotionUsageService usage) {
        this.usage = usage;
        this.carts = carts;
        this.orders = orders;
        this.clock = clock;
        this.random = random;
        this.deliveries = deliveries;
        this.deliveryDropoff = deliveryDropoff;
    }

    @Transactional
    @CustomerScoped
    public Order place(UUID customerId, UUID cartId, Instant cartUpdatedAt, OrderDraft draft) {
        return place(customerId, cartId, cartUpdatedAt, draft, new PricedOrder(List.of(), List.of(), List.of(), List.of(), 0), null);
    }

    @Transactional(readOnly = true)
    @CustomerScoped
    public boolean hasOrdered(UUID customerId) {
        return orders.existsByCustomerId(customerId);
    }

    @Transactional
    @CustomerScoped
    public Order place(
            UUID customerId, UUID cartId, Instant cartUpdatedAt, OrderDraft draft, PricedOrder promotions,
            @Nullable UUID requestId) {
        carts.lockCartsOf(customerId);
        var cart = carts.findActiveByCustomerId(customerId)
            .orElseThrow(() -> new DomainException("cannot place the order: EMPTY_CART"));
        if (!cart.id().equals(cartId) || !cart.updatedAt().equals(cartUpdatedAt)) {
            throw new ConflictException("the cart changed while the order was being placed", "CART_CHANGED", Map.of());
        }
        var firstAtRestaurant = !orders.existsByCustomerIdAndBusinessId(customerId, draft.businessId());
        var now = clock.instant();
        for (int attempt = 0; attempt < MAX_REFERENCE_ATTEMPTS; attempt++) {
            var order = Order.place(draft, OrderReference.generate(random), now);
            if (orders.insert(order, requestId)) {
                cart.markConverted(now);
                carts.save(cart);
                usage.reserve(
                    order.id(), customerId, promotions,
                    new PromotedOrder(draft.quote().subtotal().amountMinorUnits(), firstAtRestaurant));
                return order;
            }
        }
        throw new IllegalStateException("could not generate a unique order reference");
    }

    @Transactional
    @CustomerScoped
    public Order cancel(UUID customerId, UUID orderId, String reason) {
        carts.lockCartsOf(customerId);
        var order = orders.findByIdAndCustomerId(orderId, customerId)
            .orElseThrow(() -> new ResourceNotFoundException("order not found"));
        var previous = order.status();
        order.cancelByCustomer(clock.instant(), reason);
        deliveries.withdraw(orderId);
        usage.release(orderId);
        if (!orders.update(order, previous)) {
            throw new ConflictException("the order changed while it was being cancelled, please try again");
        }
        return order;
    }

    @Transactional
    @CustomerScoped
    public Order requestExpedite(UUID customerId, UUID orderId) {
        var order = orders.findByIdAndCustomerId(orderId, customerId)
            .orElseThrow(() -> new ResourceNotFoundException("order not found"));
        var previous = order.status();
        order.requestExpedite(clock.instant());
        updating(order, previous);
        return order;
    }

    @Transactional
    @CustomerScoped
    public Order changeDeliveryDetails(UUID customerId, UUID orderId, DropoffDetailsChange details) {
        var order = orders.findByIdAndCustomerId(orderId, customerId)
            .orElseThrow(() -> new ResourceNotFoundException("order not found"));
        var previous = order.status();
        order.changeDeliveryDetails(details.toDetails(), clock.instant());
        deliveryDropoff.sync(orderId, details);
        updating(order, previous);
        return order;
    }

    private void updating(Order order, OrderStatus previous) {
        if (!orders.update(order, previous)) {
            throw new ConflictException("the order changed while it was being updated, please try again");
        }
    }

    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    @CustomerScoped
    public Page<Order> list(UUID customerId, boolean includeRemoved, PageRequest pageRequest) {
        return orders.findByCustomerId(customerId, includeRemoved, pageRequest);
    }

    @Transactional
    @CustomerScoped
    public void removeFromHistory(UUID customerId, UUID orderId) {
        var order = orders.findByIdAndCustomerId(orderId, customerId)
            .orElseThrow(() -> new ResourceNotFoundException("order not found"));
        if (!order.status().isFinal()) {
            throw new ConflictException(
                "an order that is still in progress cannot be removed", "ORDER_NOT_REMOVABLE",
                Map.of("currentStatus", order.status().name()));
        }
        orders.removeFromCustomerHistory(orderId, customerId, clock.instant());
    }

    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    @CustomerScoped
    public Optional<Order> find(UUID customerId, UUID orderId) {
        return orders.findByIdAndCustomerId(orderId, customerId);
    }

    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    @CustomerScoped
    public Optional<Order> findByRequestId(UUID customerId, UUID requestId) {
        return orders.findByRequestId(customerId, requestId);
    }

    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    @CustomerScoped
    public Order get(UUID customerId, UUID orderId) {
        return orders.findByIdAndCustomerId(orderId, customerId)
            .orElseThrow(() -> new ResourceNotFoundException("order not found"));
    }
}
