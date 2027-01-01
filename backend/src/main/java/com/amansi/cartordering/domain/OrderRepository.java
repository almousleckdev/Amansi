package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

public interface OrderRepository {

    boolean insert(Order order, @Nullable UUID requestId);

    boolean existsByCustomerId(UUID customerId);

    boolean existsByCustomerIdAndBusinessId(UUID customerId, UUID businessId);

    boolean update(Order order, OrderStatus expectedStatus);

    Optional<Order> findByIdAndCustomerId(UUID orderId, UUID customerId);

    Optional<Order> findByRequestId(UUID customerId, UUID requestId);

    Page<Order> findByCustomerId(UUID customerId, boolean includeRemoved, PageRequest pageRequest);

    boolean removeFromCustomerHistory(UUID orderId, UUID customerId, Instant now);
}
