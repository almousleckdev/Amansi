package com.amansi.cartordering.domain;

import com.amansi.testsupport.PricingFixture;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Money;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.EnumSource;

import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class ArrivalEstimatorTests {

    private static final Instant NOW = Instant.parse("2026-09-26T12:00:00Z");
    private static final PricingConfig CONFIG = PricingFixture.defaults();
    private static final ArrivalEstimator ESTIMATOR = new ArrivalEstimator(20, Duration.ofMinutes(15));

    private static Order acceptedOrder(OrderStatus status, Instant acceptedAt, Integer preparationMinutes, long distance) {
        var line = OrderLine.of(UUID.randomUUID(), "Riz gras", Money.of(3000, CurrencyCode.XOF), 2, List.of());
        var quote = OrderPricing.quote(Money.of(6000, CurrencyCode.XOF), distance, CONFIG).orElseThrow();
        return Order.reconstitute(
            UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), "Chez Awa", "Awa Hamdallaye",
            null, "AMS-ABCDEFGH", status, new DeliveryAddress(GeoPoint.of(12.6968, -8.0029), "blue gate", null, null),
            quote, List.of(line), NOW, NOW, acceptedAt, null, null, null, null, null, null, null, preparationMinutes, null, NOW);
    }

    @Test
    void theEstimateIsPreparationTimePlusTravelTimeWithAFifteenMinuteWindow() {
        var order = acceptedOrder(OrderStatus.ACCEPTED, NOW, 20, 5000);

        var estimate = ESTIMATOR.estimate(order, NOW).orElseThrow();

        assertThat(estimate.earliest()).isEqualTo(NOW.plus(Duration.ofMinutes(20 + 15)));
        assertThat(estimate.latest()).isEqualTo(estimate.earliest().plus(Duration.ofMinutes(15)));
    }

    @Test
    void aKitchenRunningLateStartsTheEstimateFromNow() {
        var order = acceptedOrder(OrderStatus.PREPARING, NOW, 10, 5000);
        var later = NOW.plus(Duration.ofMinutes(30));

        var estimate = ESTIMATOR.estimate(order, later).orElseThrow();

        assertThat(estimate.earliest()).isEqualTo(later.plus(Duration.ofMinutes(15)));
    }

    @Test
    void travelTimeIsAtLeastOneMinute() {
        var order = acceptedOrder(OrderStatus.ACCEPTED, NOW, 5, 10);

        var estimate = ESTIMATOR.estimate(order, NOW).orElseThrow();

        assertThat(estimate.earliest()).isEqualTo(NOW.plus(Duration.ofMinutes(6)));
    }

    @ParameterizedTest
    @EnumSource(value = OrderStatus.class, names = {"ACCEPTED", "PREPARING", "READY_FOR_PICKUP"}, mode = EnumSource.Mode.EXCLUDE)
    void noEstimateOutsideTheKitchenAndPickupStages(OrderStatus status) {
        var order = acceptedOrder(status, NOW, 20, 5000);

        assertThat(ESTIMATOR.estimate(order, NOW)).isEmpty();
    }

    @Test
    void noEstimateWithoutAPreparationTime() {
        var order = acceptedOrder(OrderStatus.ACCEPTED, null, null, 5000);

        assertThat(ESTIMATOR.estimate(order, NOW)).isEmpty();
    }

    @Test
    void refusesNonPositiveLimits() {
        assertThatThrownBy(() -> new ArrivalEstimator(0, Duration.ofMinutes(15))).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new ArrivalEstimator(20, Duration.ZERO)).isInstanceOf(IllegalArgumentException.class);
    }
}
