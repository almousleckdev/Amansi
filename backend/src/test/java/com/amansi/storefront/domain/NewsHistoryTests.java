package com.amansi.storefront.domain;

import org.junit.jupiter.api.Test;

import java.time.Duration;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

class NewsHistoryTests {

    private static final Instant NOON = Instant.parse("2027-01-15T12:00:00Z");

    private static SentNews sent(NewsKind kind, Duration ago) {
        return new SentNews(kind, UUID.randomUUID(), NOON.minus(ago));
    }

    private static boolean allows(NewsKind kind, SentNews... sent) {
        return new NewsHistory(List.of(sent)).allows(kind, NOON, ZoneOffset.UTC);
    }

    @Test
    void twoPromotionsAndOneOpeningAWeekAtMost() {
        var twoDaysAgo = Duration.ofDays(2);

        assertThat(allows(NewsKind.PROMOTION, sent(NewsKind.PROMOTION, twoDaysAgo))).isTrue();
        assertThat(allows(NewsKind.PROMOTION, sent(NewsKind.PROMOTION, twoDaysAgo), sent(NewsKind.PROMOTION, Duration.ofDays(4)))).isFalse();
        assertThat(allows(NewsKind.PROMOTION, sent(NewsKind.PROMOTION, twoDaysAgo), sent(NewsKind.PROMOTION, Duration.ofDays(7)))).isTrue();
        assertThat(allows(NewsKind.OPENING, sent(NewsKind.OPENING, twoDaysAgo))).isFalse();
        assertThat(allows(NewsKind.OPENING, sent(NewsKind.PROMOTION, twoDaysAgo))).isTrue();
    }

    @Test
    void oneMessageADayWhateverItsKind() {
        assertThat(allows(NewsKind.PROMOTION, sent(NewsKind.OPENING, Duration.ofHours(3)))).isFalse();
    }

    @Test
    void neverBeforeNineOrFromEightInTheEvening() {
        assertThat(NewsHours.include(Instant.parse("2027-01-15T08:59:59Z"), ZoneOffset.UTC)).isFalse();
        assertThat(NewsHours.include(Instant.parse("2027-01-15T09:00:00Z"), ZoneOffset.UTC)).isTrue();
        assertThat(NewsHours.include(Instant.parse("2027-01-15T19:59:59Z"), ZoneOffset.UTC)).isTrue();
        assertThat(NewsHours.include(Instant.parse("2027-01-15T20:00:00Z"), ZoneOffset.UTC)).isFalse();
    }
}
