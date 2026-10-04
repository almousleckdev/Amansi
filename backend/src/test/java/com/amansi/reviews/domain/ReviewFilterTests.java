package com.amansi.reviews.domain;

import org.junit.jupiter.api.Test;

import java.time.Duration;
import java.time.Instant;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class ReviewFilterTests {

    private static final Instant NOW = Instant.parse("2026-10-30T12:00:00Z");

    @Test
    void allCoversEveryRatingAndEveryDate() {
        assertThat(ReviewFilter.ALL.minRating()).isEqualTo(1);
        assertThat(ReviewFilter.ALL.maxRating()).isEqualTo(5);
        assertThat(ReviewFilter.ALL.since(NOW)).isNull();
    }

    @Test
    void recentCoversOnlyTheLastThirtyDays() {
        assertThat(ReviewFilter.RECENT.since(NOW)).isEqualTo(NOW.minus(Duration.ofDays(30)));
        assertThat(ReviewFilter.RECENT.minRating()).isEqualTo(1);
        assertThat(ReviewFilter.RECENT.maxRating()).isEqualTo(5);
    }

    @Test
    void positiveCoversFourAndFive() {
        assertThat(ReviewFilter.POSITIVE.minRating()).isEqualTo(4);
        assertThat(ReviewFilter.POSITIVE.maxRating()).isEqualTo(5);
        assertThat(ReviewFilter.POSITIVE.since(NOW)).isNull();
    }

    @Test
    void negativeCoversOneAndTwo() {
        assertThat(ReviewFilter.NEGATIVE.minRating()).isEqualTo(1);
        assertThat(ReviewFilter.NEGATIVE.maxRating()).isEqualTo(2);
        assertThat(ReviewFilter.NEGATIVE.since(NOW)).isNull();
    }

    @Test
    void positiveAndNegativeUseTheSameThresholdsAsARating() {
        assertThat(ReviewFilter.POSITIVE.minRating()).isEqualTo(Rating.POSITIVE_FROM);
        assertThat(ReviewFilter.NEGATIVE.maxRating()).isEqualTo(Rating.NEGATIVE_UP_TO);
    }

    @Test
    void parsesCaseInsensitivelyAndDefaultsToAll() {
        assertThat(ReviewFilter.parse("positive")).isEqualTo(ReviewFilter.POSITIVE);
        assertThat(ReviewFilter.parse(null)).isEqualTo(ReviewFilter.ALL);
        assertThat(ReviewFilter.parse("  ")).isEqualTo(ReviewFilter.ALL);
    }

    @Test
    void anUnknownFilterIsRejected() {
        assertThatThrownBy(() -> ReviewFilter.parse("bogus")).isInstanceOf(IllegalArgumentException.class);
    }
}
