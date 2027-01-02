package com.amansi.loyalty.domain;

import com.amansi.platform.api.DomainException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import org.junit.jupiter.api.Test;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class LoyaltyProgrammeTests {

    private static final Instant NOW = Instant.parse("2027-01-02T12:00:00Z");
    private static final GiftDish RICE = new GiftDish(UUID.randomUUID(), "Riz au gras");

    private static LoyaltyProgramme saved(LoyaltyProgramme previous, boolean active, int visits, Instant now) {
        return LoyaltyProgramme.saved(previous, UUID.randomUUID(), active, visits, Money.of(3_000, CurrencyCode.XOF), RICE, now);
    }

    @Test
    void aVisitCountsFromTheMinimumAmount() {
        var programme = saved(null, true, 10, NOW);

        assertThat(programme.counts(2_999)).isFalse();
        assertThat(programme.counts(3_000)).isTrue();
    }

    @Test
    void aCardNeedsFiveToTwentyVisits() {
        assertThatThrownBy(() -> saved(null, true, 4, NOW)).isInstanceOf(DomainException.class);
        assertThatThrownBy(() -> saved(null, true, 21, NOW)).isInstanceOf(DomainException.class);
    }

    @Test
    void startedCardsFillForNinetyDaysAfterTheStopEvenWhenItIsSavedAgain() {
        var running = saved(null, true, 10, NOW);
        var stopped = saved(saved(running, false, 10, NOW), false, 12, NOW.plus(Duration.ofDays(30)));

        assertThat(stopped.stoppedAt()).isEqualTo(NOW);
        assertThat(stopped.fillsStartedCards(NOW.plus(Duration.ofDays(89)))).isTrue();
        assertThat(stopped.fillsStartedCards(NOW.plus(Duration.ofDays(90)))).isFalse();
        assertThat(saved(stopped, true, 10, NOW.plus(Duration.ofDays(91))).stoppedAt()).isNull();
    }
}
