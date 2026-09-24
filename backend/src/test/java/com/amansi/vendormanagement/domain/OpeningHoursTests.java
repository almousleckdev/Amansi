package com.amansi.vendormanagement.domain;

import org.junit.jupiter.api.Test;

import java.time.DayOfWeek;
import java.time.LocalTime;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class OpeningHoursTests {

    private static final LocalTime EIGHT = LocalTime.of(8, 0);
    private static final LocalTime TEN_PM = LocalTime.of(22, 0);

    @Test
    void everyDayCoversTheWholeWeek() {
        assertThat(OpeningHours.everyDay(EIGHT, TEN_PM).days()).hasSize(7);
    }

    @Test
    void aDayMustNotOpenAndCloseAtTheSameTime() {
        assertThatThrownBy(() -> new DaySchedule(DayOfWeek.MONDAY, EIGHT, EIGHT))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void closingBeforeOpeningMeansClosingTheNextDay() {
        assertThat(new DaySchedule(DayOfWeek.FRIDAY, TEN_PM, EIGHT).closesNextDay()).isTrue();
        assertThat(new DaySchedule(DayOfWeek.FRIDAY, EIGHT, TEN_PM).closesNextDay()).isFalse();
    }

    @Test
    void aLocationMustBeOpenAtLeastOneDay() {
        assertThatThrownBy(() -> new OpeningHours(List.of())).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void aDayCannotAppearTwice() {
        var monday = new DaySchedule(DayOfWeek.MONDAY, EIGHT, TEN_PM);
        assertThatThrownBy(() -> new OpeningHours(List.of(monday, monday))).isInstanceOf(IllegalArgumentException.class);
    }
}
