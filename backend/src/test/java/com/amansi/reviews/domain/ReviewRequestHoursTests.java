package com.amansi.reviews.domain;

import org.junit.jupiter.api.Test;

import java.time.LocalTime;

import static org.assertj.core.api.Assertions.assertThat;

class ReviewRequestHoursTests {

    @Test
    void theNightFromNineToNineIsSilent() {
        assertThat(ReviewRequestHours.allow(LocalTime.of(8, 59))).isFalse();
        assertThat(ReviewRequestHours.allow(LocalTime.of(9, 0))).isTrue();
        assertThat(ReviewRequestHours.allow(LocalTime.of(20, 59))).isTrue();
        assertThat(ReviewRequestHours.allow(LocalTime.of(21, 0))).isFalse();
    }
}
