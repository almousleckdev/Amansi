package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.TableOrder;
import com.amansi.cartordering.domain.TableOrderStatus;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record TableOrderAnswered(
    UUID customerId, UUID orderId, UUID visitId, String reference, String businessName, TableOrderStatus status,
    @Nullable String reason) {

    static TableOrderAnswered of(TableOrder order) {
        return new TableOrderAnswered(
            order.customerId(), order.id(), order.visitId(), order.reference(), order.businessDisplayName(), order.status(),
            order.progress().statusReason());
    }
}
