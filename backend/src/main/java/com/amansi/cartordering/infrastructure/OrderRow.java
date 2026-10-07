package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.CancelReason;
import com.amansi.cartordering.domain.DeliveryAddress;
import com.amansi.cartordering.domain.OrderQuote;
import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.sharedkernel.CurrencyCode;
import java.time.Instant;
import java.util.UUID;
import org.jspecify.annotations.Nullable;

record OrderRow(
    UUID id, UUID customerId, UUID businessId, UUID locationId, String businessDisplayName, String locationName,
    @Nullable String businessLogoUrl, String reference, OrderStatus status, DeliveryAddress delivery, OrderQuote quote, CurrencyCode currency,
    Instant placedAt, @Nullable Instant paidAt, @Nullable Instant acceptedAt, @Nullable Instant preparingAt,
    @Nullable Instant readyAt, @Nullable Instant deliveredAt, @Nullable Instant rejectedAt,
    @Nullable Instant cancelledAt, @Nullable CancelReason cancelReason, @Nullable String statusReason,
    @Nullable Integer preparationMinutes, @Nullable Instant expediteRequestedAt, Instant updatedAt) {
}
