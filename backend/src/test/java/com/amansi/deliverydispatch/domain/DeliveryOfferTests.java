package com.amansi.deliverydispatch.domain;

import com.amansi.platform.api.ConflictException;
import org.junit.jupiter.api.Test;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class DeliveryOfferTests {

    private static final Instant NOW = Instant.parse("2026-09-26T12:00:00Z");
    private static final Duration LIFETIME = Duration.ofSeconds(30);

    private static DeliveryOffer offer() {
        return DeliveryOffer.make(UUID.randomUUID(), UUID.randomUUID(), 2400, NOW, LIFETIME);
    }

    @Test
    void anOfferIsPendingAndExpiresAfterItsLifetime() {
        var offer = offer();

        assertThat(offer.status()).isEqualTo(OfferStatus.PENDING);
        assertThat(offer.expiresAt()).isEqualTo(NOW.plus(LIFETIME));
        assertThat(offer.isOpenAt(NOW.plusSeconds(29))).isTrue();
        assertThat(offer.isOpenAt(NOW.plusSeconds(30))).isFalse();
    }

    @Test
    void acceptingBeforeTheExpiryRecordsTheResponse() {
        var offer = offer();

        offer.accept(NOW.plusSeconds(10));

        assertThat(offer.status()).isEqualTo(OfferStatus.ACCEPTED);
        assertThat(offer.respondedAt()).isEqualTo(NOW.plusSeconds(10));
    }

    @Test
    void acceptingAfterTheExpiryIsRefusedAsNoLongerAvailable() {
        var offer = offer();

        assertThatThrownBy(() -> offer.accept(NOW.plusSeconds(30)))
            .isInstanceOfSatisfying(ConflictException.class, e -> assertThat(e.code()).isEqualTo(DeliveryOffer.UNAVAILABLE_CODE));
        assertThat(offer.status()).isEqualTo(OfferStatus.PENDING);
    }

    @Test
    void decliningRecordsTheResponseAndCannotBeUndone() {
        var offer = offer();

        offer.decline(NOW.plusSeconds(5));

        assertThat(offer.status()).isEqualTo(OfferStatus.DECLINED);
        assertThatThrownBy(() -> offer.accept(NOW.plusSeconds(6))).isInstanceOf(ConflictException.class);
    }

    @Test
    void expiringOnlyAffectsAPendingOffer() {
        var declined = offer();
        declined.decline(NOW.plusSeconds(1));
        declined.expire(NOW.plusSeconds(40));
        assertThat(declined.status()).isEqualTo(OfferStatus.DECLINED);

        var pending = offer();
        pending.expire(NOW.plusSeconds(40));
        assertThat(pending.status()).isEqualTo(OfferStatus.EXPIRED);
        assertThatThrownBy(() -> pending.decline(NOW.plusSeconds(41))).isInstanceOf(ConflictException.class);
    }
}
