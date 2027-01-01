package com.amansi.promotions.domain;

import org.junit.jupiter.api.Test;

import java.time.DayOfWeek;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.List;
import java.util.Set;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class PromotionHoursTests {

    private static final LocalTime THREE = LocalTime.of(15, 0);
    private static final LocalTime FIVE = LocalTime.of(17, 0);

    private static LocalDateTime monday(int hour, int minute) {
        return LocalDateTime.of(2027, 1, 4, hour, minute);
    }

    @Test
    void theFirstMinuteCountsAndTheLastDoesNot() {
        var quiet = new PromotionHours(Set.of(DayOfWeek.MONDAY), THREE, FIVE);

        assertThat(quiet.includes(monday(14, 59))).isFalse();
        assertThat(quiet.includes(monday(15, 0))).isTrue();
        assertThat(quiet.includes(monday(16, 59))).isTrue();
        assertThat(quiet.includes(monday(17, 0))).isFalse();
        assertThat(quiet.includes(monday(16, 0).plusDays(1))).isFalse();
    }

    @Test
    void anEveningAcrossMidnightBelongsToTheDayItStarts() {
        var match = new PromotionHours(Set.of(DayOfWeek.MONDAY), LocalTime.of(20, 0), LocalTime.of(2, 0));

        assertThat(match.includes(monday(1, 0))).isFalse();
        assertThat(match.includes(monday(20, 0))).isTrue();
        assertThat(match.includes(monday(1, 59).plusDays(1))).isTrue();
        assertThat(match.includes(monday(2, 0).plusDays(1))).isFalse();
        assertThat(match.includes(monday(20, 0).plusDays(1))).isFalse();
    }

    @Test
    void anEveningCanEndAtMidnight() {
        var evening = new PromotionHours(Set.of(DayOfWeek.MONDAY), LocalTime.of(18, 0), LocalTime.MIDNIGHT);

        assertThat(evening.includes(monday(23, 59))).isTrue();
        assertThat(evening.includes(monday(0, 0).plusDays(1))).isFalse();
    }

    @Test
    void daysWithoutHoursLastTheWholeDay() {
        var mondays = new PromotionHours(Set.of(DayOfWeek.MONDAY), null, null);

        assertThat(mondays.includes(monday(0, 0))).isTrue();
        assertThat(mondays.includes(monday(23, 59))).isTrue();
        assertThat(mondays.includes(monday(0, 0).plusDays(1))).isFalse();
    }

    @Test
    void hoursThatMeanNothingAreRefused() {
        for (var nonsense : List.<Runnable>of(
                () -> new PromotionHours(Set.of(), THREE, FIVE),
                () -> new PromotionHours(Set.of(DayOfWeek.MONDAY), THREE, THREE),
                () -> new PromotionHours(Set.of(DayOfWeek.MONDAY), THREE, null),
                () -> new PromotionHours(Set.of(DayOfWeek.MONDAY), null, FIVE))) {
            assertThatThrownBy(nonsense::run).isInstanceOf(IllegalArgumentException.class);
        }
    }
}
