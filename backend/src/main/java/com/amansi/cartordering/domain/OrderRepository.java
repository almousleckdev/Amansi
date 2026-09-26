package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;

import java.util.Optional;
import java.util.UUID;

public interface OrderRepository {

    boolean insert(Order order);

    void update(Order order);

    Optional<Order> findByIdAndCustomerId(UUID orderId, UUID customerId);

    Page<Order> findByCustomerId(UUID customerId, PageRequest pageRequest);
}
