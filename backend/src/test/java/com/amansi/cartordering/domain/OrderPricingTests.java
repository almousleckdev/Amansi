package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class OrderPricingTests {

    private static final PricingConfig DEFAULTS = new PricingConfig(500, 100, 3000, 750, 150);

    private static Money xof(long amount) {
        return Money.of(amount, CurrencyCode.XOF);
    }

    @Test
    void theWorkedExample() {
        var quote = OrderPricing.quote(xof(5000), 6400, DEFAULTS);

        assertThat(quote.subtotal()).isEqualTo(xof(5000));
        assertThat(quote.deliveryFee()).isEqualTo(xof(1140));
        assertThat(quote.commission()).isEqualTo(xof(750));
        assertThat(quote.driverFee()).isEqualTo(xof(150));
        assertThat(quote.total()).isEqualTo(xof(6890));
        assertThat(quote.distanceMeters()).isEqualTo(6400);
    }

    @Test
    void theServiceFeeIsTheSameWhateverIsOrdered() {
        for (long subtotal : new long[] {0, 1, 999, 2500, 5000, 10000, 50000, 123457}) {
            assertThat(OrderPricing.quote(xof(subtotal), 1000, DEFAULTS).commission()).isEqualTo(xof(750));
        }
    }

    @Test
    void twoDishesCostTheSameServiceFeeAsOne() {
        var oneDish = OrderPricing.quote(xof(5000), 3000, DEFAULTS);
        var twoDishes = OrderPricing.quote(xof(10000), 3000, DEFAULTS);

        assertThat(twoDishes.commission()).isEqualTo(oneDish.commission());
        assertThat(twoDishes.total()).isEqualTo(oneDish.total().add(xof(5000)));
    }

    @Test
    void theDriverFeeIsNeverAddedToWhatTheCustomerPays() {
        var quote = OrderPricing.quote(xof(5000), 6400, DEFAULTS);

        assertThat(quote.total()).isEqualTo(quote.subtotal().add(quote.deliveryFee()).add(quote.commission()));
    }

    @Test
    void theFeeAtDistanceZeroIsTheBaseFee() {
        assertThat(OrderPricing.quote(xof(5000), 0, DEFAULTS).deliveryFee()).isEqualTo(xof(500));
    }

    @Test
    void theDistancePartOfTheFeeRoundsHalvesUpToWholeXof() {
        assertThat(OrderPricing.quote(xof(5000), 4, DEFAULTS).deliveryFee()).isEqualTo(xof(500));
        assertThat(OrderPricing.quote(xof(5000), 5, DEFAULTS).deliveryFee()).isEqualTo(xof(501));
        assertThat(OrderPricing.quote(xof(5000), 100, DEFAULTS).deliveryFee()).isEqualTo(xof(510));
        assertThat(OrderPricing.quote(xof(5000), 6437, DEFAULTS).deliveryFee()).isEqualTo(xof(1144));
    }

    @Test
    void theDistanceIsRoundedToWholeMetresHalfUpAndReportedRounded() {
        var quote = OrderPricing.quote(xof(5000), 6399.5, DEFAULTS);

        assertThat(quote.distanceMeters()).isEqualTo(6400);
        assertThat(quote.deliveryFee()).isEqualTo(xof(1140));
        assertThat(OrderPricing.quote(xof(5000), 6399.4, DEFAULTS).distanceMeters()).isEqualTo(6399);
    }

    @Test
    void theFeeIsCappedAtTheMaximum() {
        assertThat(OrderPricing.quote(xof(5000), 25000, DEFAULTS).deliveryFee()).isEqualTo(xof(3000));
        assertThat(OrderPricing.quote(xof(5000), 24999, DEFAULTS).deliveryFee()).isEqualTo(xof(3000));
        assertThat(OrderPricing.quote(xof(5000), 24000, DEFAULTS).deliveryFee()).isEqualTo(xof(2900));
        assertThat(OrderPricing.quote(xof(5000), 25100, DEFAULTS).deliveryFee()).isEqualTo(xof(3000));
        assertThat(OrderPricing.quote(xof(5000), 100000, DEFAULTS).deliveryFee()).isEqualTo(xof(3000));
    }

    @Test
    void theTotalIsAlwaysTheSumOfItsParts() {
        for (long subtotal : new long[] {0, 1, 999, 5000, 5010, 123457}) {
            for (double metres : new double[] {0, 1, 499.5, 6400, 24999, 30000}) {
                var quote = OrderPricing.quote(xof(subtotal), metres, DEFAULTS);

                assertThat(quote.total()).isEqualTo(quote.subtotal().add(quote.deliveryFee()).add(quote.commission()));
            }
        }
    }

    @Test
    void theConfigurationValuesAreHonored() {
        var custom = new PricingConfig(1000, 200, 5000, 500, 100);

        var quote = OrderPricing.quote(xof(10000), 2500, custom);

        assertThat(quote.deliveryFee()).isEqualTo(xof(1500));
        assertThat(quote.commission()).isEqualTo(xof(500));
        assertThat(quote.driverFee()).isEqualTo(xof(100));
        assertThat(quote.total()).isEqualTo(xof(12000));
    }

    @Test
    void invalidDistancesAreRejected() {
        assertThatThrownBy(() -> OrderPricing.quote(xof(5000), -1, DEFAULTS)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> OrderPricing.quote(xof(5000), Double.NaN, DEFAULTS)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> OrderPricing.quote(xof(5000), Double.POSITIVE_INFINITY, DEFAULTS))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void invalidConfigurationIsRejected() {
        assertThatThrownBy(() -> new PricingConfig(-1, 100, 3000, 750, 150)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new PricingConfig(500, -1, 3000, 750, 150)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new PricingConfig(500, 100, 400, 750, 150)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new PricingConfig(500, 100, 3000, -1, 150)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new PricingConfig(500, 100, 3000, 750, -1)).isInstanceOf(IllegalArgumentException.class);
    }
}
