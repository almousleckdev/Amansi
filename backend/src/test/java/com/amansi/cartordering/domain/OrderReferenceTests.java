package com.amansi.cartordering.domain;

import org.junit.jupiter.api.Test;

import java.security.SecureRandom;
import java.util.HashSet;
import java.util.random.RandomGenerator;

import static org.assertj.core.api.Assertions.assertThat;

class OrderReferenceTests {

    private static final class Scripted implements RandomGenerator {

        private final int value;

        private Scripted(int value) {
            this.value = value;
        }

        @Override
        public long nextLong() {
            return value;
        }

        @Override
        public int nextInt(int bound) {
            return value;
        }
    }

    @Test
    void aReferenceIsThePrefixPlusEightCharactersFromTheAlphabet() {
        var reference = OrderReference.generate(new SecureRandom());

        assertThat(reference).matches("AMS-[ABCDEFGHJKLMNPQRSTUVWXYZ23456789]{8}");
        assertThat(OrderReference.isValid(reference)).isTrue();
    }

    @Test
    void theAlphabetHasNoAmbiguousCharacters() {
        var seen = new HashSet<Character>();
        var random = new SecureRandom();
        for (int i = 0; i < 500; i++) {
            OrderReference.generate(random).substring(4).chars().forEach(c -> seen.add((char) c));
        }

        assertThat(seen).doesNotContain('I', 'O', '0', '1');
        assertThat(seen.size()).isGreaterThan(20);
    }

    @Test
    void theReferenceIsDrivenByTheGivenRandomSource() {
        assertThat(OrderReference.generate(new Scripted(0))).isEqualTo("AMS-AAAAAAAA");
        assertThat(OrderReference.generate(new Scripted(31))).isEqualTo("AMS-99999999");
    }

    @Test
    void validityChecksTheWholeFormat() {
        assertThat(OrderReference.isValid("AMS-ABCDEFGH")).isTrue();
        assertThat(OrderReference.isValid("AMS-ABCDEFG")).isFalse();
        assertThat(OrderReference.isValid("AMS-ABCDEFGHI")).isFalse();
        assertThat(OrderReference.isValid("XYZ-ABCDEFGH")).isFalse();
        assertThat(OrderReference.isValid("AMS-ABCDEFG0")).isFalse();
        assertThat(OrderReference.isValid("AMS-abcdefgh")).isFalse();
    }
}
