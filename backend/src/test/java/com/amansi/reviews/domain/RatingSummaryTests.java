package com.amansi.reviews.domain;

import org.junit.jupiter.api.Test;

import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;

class RatingSummaryTests {

    @Test
    void noReviewsMeansZeroCountAndAnEmptyDistribution() {
        var summary = RatingSummary.empty();

        assertThat(summary.count()).isZero();
        assertThat(summary.average()).isZero();
        assertThat(summary.distribution()).containsOnlyKeys(5, 4, 3, 2, 1).containsValues(0L);
        assertThat(summary.hasReviews()).isFalse();
    }

    @Test
    void theAverageIsRoundedToOneDecimalHalfUp() {
        var summary = RatingSummary.of(Map.of(5, 2L, 4, 1L));

        assertThat(summary.count()).isEqualTo(3);
        assertThat(summary.average()).isEqualTo(4.7);
    }

    @Test
    void aSingleReviewIsItsOwnAverage() {
        assertThat(RatingSummary.of(Map.of(3, 1L)).average()).isEqualTo(3.0);
    }

    @Test
    void missingStarsCountAsZeroAndTheDistributionRunsFromFiveToOne() {
        var summary = RatingSummary.of(Map.of(5, 2L, 1, 1L));

        assertThat(summary.distribution()).containsExactly(
            Map.entry(5, 2L), Map.entry(4, 0L), Map.entry(3, 0L), Map.entry(2, 0L), Map.entry(1, 1L));
        assertThat(summary.hasReviews()).isTrue();
    }

    @Test
    void halfAStarRoundsUp() {
        assertThat(RatingSummary.of(Map.of(5, 1L, 4, 1L)).average()).isEqualTo(4.5);
        assertThat(RatingSummary.of(Map.of(5, 1L, 4, 3L)).average()).isEqualTo(4.3);
    }
}
