package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;

import java.util.Optional;
import java.util.UUID;

public interface AdminOrderRepository {

    Page<Order> search(AdminOrderFilter filter, PageRequest pageRequest);

    Optional<Order> findById(UUID orderId);
}
