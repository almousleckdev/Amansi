package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.Cart;
import com.amansi.cartordering.domain.CartLimits;
import com.amansi.cartordering.domain.CartRepository;
import com.amansi.cartordering.domain.ProductSpec;
import com.amansi.customeridentity.application.CustomerScoped;
import com.amansi.platform.api.ResourceNotFoundException;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Service
public class CartTransactions {

    private final CartRepository repository;
    private final Clock clock;
    private final CartLimits limits;

    public CartTransactions(
            CartRepository repository, Clock clock,
            @Value("${amansi.cart.max-quantity-per-line:20}") int maxQuantityPerLine,
            @Value("${amansi.cart.max-lines:30}") int maxLines) {
        this.repository = repository;
        this.clock = clock;
        this.limits = new CartLimits(maxQuantityPerLine, maxLines);
    }

    @Transactional
    @CustomerScoped
    public void add(
            UUID customerId, UUID businessId, UUID locationId, ProductSpec product, List<UUID> optionIds, int quantity) {
        repository.lockCartsOf(customerId);
        var now = clock.instant();
        var cart = repository.findActiveByCustomerId(customerId)
            .orElseGet(() -> Cart.start(customerId, businessId, locationId, now));
        cart.addLine(locationId, product, optionIds, quantity, limits, now);
        repository.save(cart);
    }

    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    @CustomerScoped
    public Optional<Cart> findActive(UUID customerId) {
        return repository.findActiveByCustomerId(customerId);
    }

    @Transactional
    @CustomerScoped
    public void changeQuantity(UUID customerId, UUID lineId, int quantity) {
        repository.lockCartsOf(customerId);
        var cart = requireActive(customerId);
        cart.changeQuantity(lineId, quantity, limits, clock.instant());
        repository.save(cart);
    }

    @Transactional
    @CustomerScoped
    public void removeLine(UUID customerId, UUID lineId) {
        repository.lockCartsOf(customerId);
        var cart = requireActive(customerId);
        cart.removeLine(lineId, clock.instant());
        repository.save(cart);
    }

    @Transactional
    @CustomerScoped
    public void clear(UUID customerId) {
        repository.lockCartsOf(customerId);
        repository.findActiveByCustomerId(customerId).ifPresent(cart -> {
            cart.abandon(clock.instant());
            repository.save(cart);
        });
    }

    private Cart requireActive(UUID customerId) {
        return repository.findActiveByCustomerId(customerId)
            .orElseThrow(() -> new ResourceNotFoundException("cart line not found"));
    }
}
