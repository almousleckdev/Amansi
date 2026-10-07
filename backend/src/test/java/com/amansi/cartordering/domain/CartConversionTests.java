package com.amansi.cartordering.domain;

import com.amansi.platform.api.DomainException;
import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class CartConversionTests {

    private static final Instant NOW = Instant.parse("2026-09-26T12:00:00Z");

    private static Cart cart() {
        return Cart.start(UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), NOW);
    }

    @Test
    void markConvertedConvertsAnActiveCart() {
        var cart = cart();
        var later = NOW.plusSeconds(30);

        cart.markConverted(later);

        assertThat(cart.status()).isEqualTo(CartStatus.CONVERTED);
        assertThat(cart.updatedAt()).isEqualTo(later);
    }

    @Test
    void anAbandonedOrConvertedCartCannotBeConverted() {
        var abandoned = cart();
        abandoned.abandon(NOW);
        var converted = cart();
        converted.markConverted(NOW);

        assertThatThrownBy(() -> abandoned.markConverted(NOW)).isInstanceOf(DomainException.class);
        assertThatThrownBy(() -> converted.markConverted(NOW)).isInstanceOf(DomainException.class);
    }
}
