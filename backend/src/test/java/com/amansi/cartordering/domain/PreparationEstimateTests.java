package com.amansi.cartordering.domain;

import java.time.Instant;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class PreparationEstimateTests {

    private static final Instant ACCEPTED = Instant.parse("2026-10-20T12:30:00Z");

    @Test
    void anOrderIsReadyOnceItsPreparationTimeHasPassed() {
        assertThat(PreparationEstimate.readyAt(ACCEPTED, 20)).isEqualTo(Instant.parse("2026-10-20T12:50:00Z"));
    }

    @Test
    void withoutAnAnswerOrAPreparationTimeNothingIsPromised() {
        assertThat(PreparationEstimate.readyAt(null, 20)).isNull();
        assertThat(PreparationEstimate.readyAt(ACCEPTED, null)).isNull();
    }
}
