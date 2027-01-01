package com.amansi.cartordering.domain;

import com.amansi.platform.api.ConflictException;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.Map;

public record TableOrderProgress(
    TableOrderStatus status, @Nullable Instant acceptedAt, @Nullable Instant preparingAt, @Nullable Instant servedAt,
    @Nullable Instant rejectedAt, @Nullable Instant cancelledAt, @Nullable CancelReason cancelReason,
    @Nullable String statusReason, Instant updatedAt) {

    static TableOrderProgress placed(PaymentMethod payment, Instant now) {
        return new TableOrderProgress(
            payment == PaymentMethod.CASH ? TableOrderStatus.PLACED : TableOrderStatus.PENDING_PAYMENT,
            null, null, null, null, null, null, null, now);
    }

    TableOrderProgress accepted(Instant now) {
        require(TableOrderStatus.PLACED);
        return new TableOrderProgress(TableOrderStatus.ACCEPTED, now, null, null, null, null, null, null, now);
    }

    TableOrderProgress preparing(Instant now) {
        require(TableOrderStatus.ACCEPTED);
        return new TableOrderProgress(TableOrderStatus.PREPARING, acceptedAt, now, null, null, null, null, null, now);
    }

    TableOrderProgress served(Instant now) {
        require(TableOrderStatus.PREPARING);
        return new TableOrderProgress(TableOrderStatus.SERVED, acceptedAt, preparingAt, now, null, null, null, null, now);
    }

    TableOrderProgress rejected(Instant now, String reason) {
        require(TableOrderStatus.PLACED);
        return new TableOrderProgress(
            TableOrderStatus.REJECTED, null, null, null, now, null, null, StatusReason.normalized(reason), now);
    }

    TableOrderProgress cancelledByRestaurant(Instant now, String reason) {
        require(TableOrderStatus.ACCEPTED);
        return new TableOrderProgress(
            TableOrderStatus.CANCELLED, acceptedAt, null, null, null, now, CancelReason.VENDOR_CANCELLED,
            StatusReason.normalized(reason), now);
    }

    TableOrderProgress cancelledByCustomer(Instant now) {
        if (status != TableOrderStatus.PENDING_PAYMENT && status != TableOrderStatus.PLACED) {
            throw new ConflictException(
                "the restaurant has already answered this order", "TABLE_ORDER_ANSWERED", Map.of("status", status.name()));
        }
        return new TableOrderProgress(
            TableOrderStatus.CANCELLED, null, null, null, null, now, CancelReason.CUSTOMER_REQUEST, null, now);
    }

    private void require(TableOrderStatus expected) {
        if (status != expected) {
            throw new ConflictException(
                "this order changed, please refresh", "TABLE_ORDER_CHANGED", Map.of("status", status.name()));
        }
    }
}
