package com.amansi.sharedkernel;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class MoneyTests {

    @Test
    void addsTwoAmountsInTheSameCurrency() {
        var five = Money.of(500, CurrencyCode.XOF);
        var three = Money.of(300, CurrencyCode.XOF);

        assertThat(five.add(three)).isEqualTo(Money.of(800, CurrencyCode.XOF));
    }

    @Test
    void rejectsAddingDifferentCurrencies() {
        var xof = Money.of(500, CurrencyCode.XOF);
        var usd = Money.of(500, CurrencyCode.USD);

        assertThatThrownBy(() -> xof.add(usd)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void zeroAmountIsZero() {
        assertThat(Money.zero(CurrencyCode.XOF).isZero()).isTrue();
        assertThat(Money.of(1, CurrencyCode.XOF).isZero()).isFalse();
    }

    @Test
    void rejectsNegativeConstructionWhenNotExplicitlyAllowed() {
        assertThatThrownBy(() -> Money.of(-1, CurrencyCode.XOF))
            .isInstanceOf(IllegalArgumentException.class);
    }
}
