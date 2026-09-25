package com.amansi.sharedkernel;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class MoneyMultiplicationTests {

    @Test
    void timesMultipliesTheAmountAndKeepsTheCurrency() {
        assertThat(Money.of(2500, CurrencyCode.XOF).times(3)).isEqualTo(Money.of(7500, CurrencyCode.XOF));
    }

    @Test
    void timesZeroIsZero() {
        assertThat(Money.of(2500, CurrencyCode.XOF).times(0)).isEqualTo(Money.zero(CurrencyCode.XOF));
    }

    @Test
    void aNegativeFactorIsRejected() {
        assertThatThrownBy(() -> Money.of(2500, CurrencyCode.XOF).times(-1)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void overflowIsRejected() {
        assertThatThrownBy(() -> Money.of(Long.MAX_VALUE, CurrencyCode.XOF).times(2)).isInstanceOf(ArithmeticException.class);
    }
}
