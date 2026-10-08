package com.amansi.chat.domain;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface OrderChatContextProvider {

    Optional<OrderChatContext> of(UUID orderId);

    Optional<OrderChatContext> activeBetween(UUID customerId, UUID businessId);

    List<OrderChatContext> activeOfCustomer(UUID customerId);

    List<OrderChatContext> activeOfBusiness(UUID businessId);

    Optional<OrderChatContext> activeOfRider(UUID riderId);
}
