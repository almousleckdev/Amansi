package com.amansi.cartordering.domain;

import com.amansi.platform.api.ConflictException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.EnumSource;

import java.time.Instant;
import java.util.EnumSet;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.function.UnaryOperator;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class TableOrderTransitionTests {

    private static final Instant NOW = Instant.parse("2026-09-26T12:00:00Z");
    private static final Instant LATER = NOW.plusSeconds(60);
    private static final Set<TableOrderStatus> RUNNING =
        EnumSet.of(TableOrderStatus.PLACED, TableOrderStatus.ACCEPTED, TableOrderStatus.PREPARING);

    private static TableOrder orderIn(TableOrderStatus status) {
        var progress = new TableOrderProgress(status, null, null, null, null, null, null, null, NOW);
        return new TableOrder(
            UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), "Chez Awa",
            "Hamdallaye", null, "AMS-ABCDEFGH", PaymentMethod.APP, Money.of(2500, CurrencyCode.XOF), List.of(), NOW,
            status == TableOrderStatus.PENDING_PAYMENT ? null : NOW, progress);
    }

    private static void assertOnlyFrom(
            Set<TableOrderStatus> allowed, TableOrderStatus status, UnaryOperator<TableOrder> change, TableOrderStatus target) {
        var order = orderIn(status);
        if (allowed.contains(status)) {
            assertThat(change.apply(order).status()).isEqualTo(target);
        } else {
            assertThatThrownBy(() -> change.apply(order)).isInstanceOf(ConflictException.class);
        }
    }

    @ParameterizedTest
    @EnumSource(TableOrderStatus.class)
    void everyStepIsAllowedOnlyFromTheOneBefore(TableOrderStatus status) {
        assertOnlyFrom(Set.of(TableOrderStatus.PLACED), status, order -> order.accept(LATER), TableOrderStatus.ACCEPTED);
        assertOnlyFrom(
            Set.of(TableOrderStatus.PLACED), status, order -> order.reject(LATER, "Plus de riz"), TableOrderStatus.REJECTED);
        assertOnlyFrom(
            Set.of(TableOrderStatus.ACCEPTED), status, order -> order.startPreparing(LATER), TableOrderStatus.PREPARING);
        assertOnlyFrom(Set.of(TableOrderStatus.PREPARING), status, order -> order.serve(LATER), TableOrderStatus.SERVED);
    }

    @ParameterizedTest
    @EnumSource(TableOrderStatus.class)
    void theCustomerCancelsOnlyBeforeTheRestaurantAccepts(TableOrderStatus status) {
        assertOnlyFrom(
            Set.of(TableOrderStatus.PENDING_PAYMENT, TableOrderStatus.PLACED), status, order -> order.cancelByCustomer(LATER),
            TableOrderStatus.CANCELLED);
    }

    @ParameterizedTest
    @EnumSource(TableOrderStatus.class)
    void aServedOrderIsNeverRefundable(TableOrderStatus status) {
        assertThat(orderIn(status).isRefundable())
            .isEqualTo(status == TableOrderStatus.REJECTED || status == TableOrderStatus.CANCELLED);
        assertThat(status.isFinal()).isEqualTo(!RUNNING.contains(status) && status != TableOrderStatus.PENDING_PAYMENT);
    }
}
