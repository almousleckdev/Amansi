package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.CancelReason;
import com.amansi.cartordering.domain.CartRepository;
import com.amansi.cartordering.domain.Order;
import com.amansi.cartordering.domain.OrderDraft;
import com.amansi.cartordering.domain.OrderReference;
import com.amansi.cartordering.domain.OrderRepository;
import com.amansi.customeridentity.application.CustomerScoped;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.Instant;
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

    public OrderTransactions(CartRepository carts, OrderRepository orders, Clock clock, RandomGenerator random) {
        this.carts = carts;
        this.orders = orders;
        this.clock = clock;
        this.random = random;
    }

    @Transactional
    @CustomerScoped
    public Order place(UUID customerId, UUID cartId, Instant cartUpdatedAt, OrderDraft draft) {
        carts.lockCartsOf(customerId);
        var cart = carts.findActiveByCustomerId(customerId)
            .orElseThrow(() -> new DomainException("cannot place the order: EMPTY_CART"));
        if (!cart.id().equals(cartId) || !cart.updatedAt().equals(cartUpdatedAt)) {
            throw new ConflictException("the cart changed while the order was being placed", "CART_CHANGED", Map.of());
        }
        var now = clock.instant();
        for (int attempt = 0; attempt < MAX_REFERENCE_ATTEMPTS; attempt++) {
            var order = Order.place(draft, OrderReference.generate(random), now);
            if (orders.insert(order)) {
                cart.markConverted(now);
                carts.save(cart);
                return order;
            }
        }
        throw new IllegalStateException("could not generate a unique order reference");
    }

    @Transactional
    @CustomerScoped
    public Order cancel(UUID customerId, UUID orderId) {
        carts.lockCartsOf(customerId);
        var order = orders.findByIdAndCustomerId(orderId, customerId)
            .orElseThrow(() -> new ResourceNotFoundException("order not found"));
        var previous = order.status();
        order.cancel(clock.instant(), CancelReason.CUSTOMER_REQUEST);
        if (!orders.update(order, previous)) {
            throw new ConflictException("the order changed while it was being cancelled, please try again");
        }
        return order;
    }

    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    @CustomerScoped
    public Page<Order> list(UUID customerId, PageRequest pageRequest) {
        return orders.findByCustomerId(customerId, pageRequest);
    }

    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    @CustomerScoped
    public Optional<Order> find(UUID customerId, UUID orderId) {
        return orders.findByIdAndCustomerId(orderId, customerId);
    }

    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    @CustomerScoped
    public Order get(UUID customerId, UUID orderId) {
        return orders.findByIdAndCustomerId(orderId, customerId)
            .orElseThrow(() -> new ResourceNotFoundException("order not found"));
    }
}
