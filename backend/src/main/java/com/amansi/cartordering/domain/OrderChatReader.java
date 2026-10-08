package com.amansi.cartordering.domain;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface OrderChatReader {

    Optional<OrderChatSnapshot> find(UUID orderId);

    List<OrderChatSnapshot> activeOfCustomer(UUID customerId);

    List<OrderChatSnapshot> activeOfBusiness(UUID businessId);
}
