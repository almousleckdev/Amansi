package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

public interface OrderRepository {

    boolean insert(Order order);

    boolean existsByCustomerId(UUID customerId);

    boolean update(Order order, OrderStatus expectedStatus);

    Optional<Order> findByIdAndCustomerId(UUID orderId, UUID customerId);

    Page<Order> findByCustomerId(UUID customerId, boolean includeRemoved, PageRequest pageRequest);

    boolean removeFromCustomerHistory(UUID orderId, UUID customerId, Instant now);
}
