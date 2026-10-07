package com.amansi.deliverydispatch.domain;

import org.junit.jupiter.api.Test;

import java.util.Random;

import static org.assertj.core.api.Assertions.assertThat;

class DeliveryCodeTests {

    @Test
    void aGeneratedCodeIsFourDigitsIncludingLeadingZeros() {
        var random = new Random(42);

        for (var i = 0; i < 500; i++) {
            assertThat(DeliveryCode.generate(random)).matches("\\d{4}");
        }
        assertThat(DeliveryCode.generate(new Random() {
            @Override
            public int nextInt(int bound) {
                return 7;
            }
        })).isEqualTo("0007");
    }

    @Test
    void aCodeMatchesOnlyItselfIgnoringSurroundingSpaces() {
        assertThat(DeliveryCode.matches("4821", "4821")).isTrue();
        assertThat(DeliveryCode.matches("4821", " 4821 ")).isTrue();
        assertThat(DeliveryCode.matches("4821", "4822")).isFalse();
        assertThat(DeliveryCode.matches("4821", "")).isFalse();
        assertThat(DeliveryCode.matches("4821", "48210")).isFalse();
    }
}
