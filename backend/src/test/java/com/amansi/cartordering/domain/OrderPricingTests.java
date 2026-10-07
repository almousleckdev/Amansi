package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.testsupport.PricingFixture;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class OrderPricingTests {

    private static final PricingConfig DEFAULTS = PricingFixture.defaults();

    private static Money xof(long amount) {
        return Money.of(amount, CurrencyCode.XOF);
    }

    private static OrderQuote quote(long food, double metres) {
        return OrderPricing.quote(xof(food), metres, DEFAULTS).orElseThrow();
    }

    @Test
    void aFiveThousandFoodOrderAtTwoKilometres() {
        var quote = quote(5000, 2000);

        assertThat(quote.subtotal()).isEqualTo(xof(5000));
        assertThat(quote.commission()).isEqualTo(xof(750));
        assertThat(quote.deliveryFee()).isEqualTo(xof(500));
        assertThat(quote.driverFee()).isEqualTo(xof(0));
        assertThat(quote.total()).isEqualTo(xof(6250));
        assertThat(quote.distanceMeters()).isEqualTo(2000);
    }

    @Test
    void aFiveThousandFoodOrderAtFourKilometres() {
        var quote = quote(5000, 4000);

        assertThat(quote.commission()).isEqualTo(xof(750));
        assertThat(quote.deliveryFee()).isEqualTo(xof(1000));
        assertThat(quote.total()).isEqualTo(xof(6750));
    }

    @ParameterizedTest
    @CsvSource({
        "0, 500", "500, 500", "1000, 500", "1999, 500", "2000, 500", "2999, 500",
        "3000, 1000", "4000, 1000", "5000, 1000", "5999, 1000",
        "6000, 1500", "8000, 1600", "11000, 1750", "13000, 1850", "15000, 1950", "15999, 2000"})
    void theDeliveryFeeFollowsTheDistanceBands(long metres, long expectedFee) {
        assertThat(quote(5000, metres).deliveryFee()).isEqualTo(xof(expectedFee));
    }

    @Test
    void theFeeNeverFallsAsTheDistanceGrows() {
        var previous = 0L;
        for (long metres = 0; metres < 16000; metres += 25) {
            var fee = quote(5000, metres).deliveryFee().amountMinorUnits();
            assertThat(fee).isGreaterThanOrEqualTo(previous);
            previous = fee;
        }
    }

    @Test
    void theFeeNeverExceedsTheConfiguredMaximum() {
        for (long metres = 0; metres < 16000; metres += 7) {
            assertThat(quote(5000, metres).deliveryFee().amountMinorUnits()).isBetween(500L, 2000L);
        }
    }

    @ParameterizedTest
    @CsvSource({"16000", "16001", "20000", "100000"})
    void sixteenKilometresOrMoreIsNotDelivered(long metres) {
        assertThat(OrderPricing.quote(xof(5000), metres, DEFAULTS)).isEmpty();
    }

    @Test
    void justUnderSixteenKilometresIsStillDelivered() {
        assertThat(OrderPricing.quote(xof(5000), 15999, DEFAULTS)).isPresent();
    }

    @ParameterizedTest
    @CsvSource({"5000, 750", "10000, 1500", "6000, 900", "7777, 1167", "5001, 750", "5003, 750", "5004, 751", "123457, 18519"})
    void theCommissionIsFifteenPercentOfTheFoodRoundedHalfUp(long food, long expectedCommission) {
        assertThat(quote(food, 2000).commission()).isEqualTo(xof(expectedCommission));
    }

    @Test
    void theCommissionIsOnTopOfTheFoodNeverTakenFromIt() {
        var quote = quote(10000, 4000);

        assertThat(quote.subtotal()).isEqualTo(xof(10000));
        assertThat(quote.total()).isEqualTo(quote.subtotal().add(quote.deliveryFee()).add(quote.commission()));
        assertThat(quote.total()).isEqualTo(xof(10000 + 1500 + 1000));
    }

    @Test
    void anOrderBelowTheMinimumDoesNotMeetIt() {
        assertThat(OrderPricing.meetsMinimum(xof(4999), DEFAULTS)).isFalse();
        assertThat(OrderPricing.meetsMinimum(xof(5000), DEFAULTS)).isTrue();
        assertThat(OrderPricing.meetsMinimum(xof(0), DEFAULTS)).isFalse();
    }

    @Test
    void anUndeliverableQuoteChargesNoDeliveryFee() {
        var quote = OrderPricing.undeliverable(xof(5000), 20000, DEFAULTS);

        assertThat(quote.deliveryFee()).isEqualTo(xof(0));
        assertThat(quote.commission()).isEqualTo(xof(750));
    }

    @Test
    void aBadDistanceIsRefused() {
        assertThatThrownBy(() -> OrderPricing.quote(xof(5000), -1, DEFAULTS)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> OrderPricing.quote(xof(5000), Double.NaN, DEFAULTS)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> OrderPricing.quote(xof(5000), Double.POSITIVE_INFINITY, DEFAULTS))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void theRulesAreConfigurableWithoutTouchingTheCode() {
        var custom = new PricingConfig(
            new DeliveryFeeSchedule(List.of(new DeliveryFeeTier(1000, 300)), new DeliveryFeeRamp(1000, 5000, 600, 900, 100)),
            1000, 50, 2000);

        var near = OrderPricing.quote(xof(2000), 500, custom).orElseThrow();
        var far = OrderPricing.quote(xof(2000), 4999, custom).orElseThrow();

        assertThat(near.deliveryFee()).isEqualTo(xof(300));
        assertThat(near.commission()).isEqualTo(xof(200));
        assertThat(near.driverFee()).isEqualTo(xof(50));
        assertThat(far.deliveryFee()).isEqualTo(xof(900));
        assertThat(OrderPricing.quote(xof(2000), 5000, custom)).isEmpty();
    }

    @Test
    void invalidConfigurationIsRefused() {
        var schedule = PricingFixture.schedule();
        assertThatThrownBy(() -> new PricingConfig(schedule, -1, 0, 5000)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new PricingConfig(schedule, 10001, 0, 5000)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new PricingConfig(schedule, 1500, -1, 5000)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new PricingConfig(schedule, 1500, 2001, 5000)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new PricingConfig(schedule, 1500, 0, -1)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void aScheduleWithGapsOrDisorderIsRefused() {
        assertThatThrownBy(() -> new DeliveryFeeSchedule(
                List.of(new DeliveryFeeTier(3000, 500), new DeliveryFeeTier(2000, 700)), new DeliveryFeeRamp(2000, 9000, 1000, 2000, 50)))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new DeliveryFeeSchedule(
                List.of(new DeliveryFeeTier(3000, 500)), new DeliveryFeeRamp(4000, 9000, 1000, 2000, 50)))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void theCustomerAlwaysPaysExactlyTheSumOfTheParts() {
        for (long food = 5000; food <= 60000; food += 1237) {
            for (long metres = 0; metres < 16000; metres += 777) {
                var q = quote(food, metres);
                assertThat(q.total().amountMinorUnits())
                    .isEqualTo(q.subtotal().amountMinorUnits() + q.deliveryFee().amountMinorUnits() + q.commission().amountMinorUnits());
            }
        }
    }
}
