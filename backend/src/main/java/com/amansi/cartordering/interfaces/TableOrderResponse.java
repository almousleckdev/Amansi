package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.TableOrderWindows;
import com.amansi.cartordering.domain.TableOrder;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record TableOrderResponse(
    UUID id, String reference, String status, String payment, CartPriceResponse total, List<OrderLineResponse> lines,
    Instant placedAt, @Nullable Instant paidAt, @Nullable Instant acceptedAt, @Nullable Instant preparingAt,
    @Nullable Instant servedAt, @Nullable String cancelReason, @Nullable String statusReason, boolean refundable,
    @Nullable Instant paymentDeadline, @Nullable Instant answerDeadline,
    @Nullable UUID orderedBy, @Nullable UUID paidBy) {

    static TableOrderResponse from(
            TableOrder order, TableOrderWindows windows, @Nullable UUID orderedBy, @Nullable UUID paidBy) {
        var progress = order.progress();
        return new TableOrderResponse(
            order.id(), order.reference(), order.status().name(), order.payment().name(), CartPriceResponse.from(order.total()),
            OrderLineResponse.listOf(order.lines()), order.placedAt(), order.paidAt(), progress.acceptedAt(),
            progress.preparingAt(), progress.servedAt(), progress.cancelReason() == null ? null : progress.cancelReason().name(),
            progress.statusReason(), order.isRefundable(), order.paymentDeadline(windows.payment()),
            order.answerDeadline(windows.answer()), orderedBy, paidBy);
    }
}
