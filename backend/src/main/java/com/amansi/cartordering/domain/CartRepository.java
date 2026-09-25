package com.amansi.cartordering.domain;

import java.util.Optional;
import java.util.UUID;

public interface CartRepository {

    Optional<Cart> findActiveByCustomerId(UUID customerId);

    void save(Cart cart);

    void lockCartsOf(UUID customerId);
}
