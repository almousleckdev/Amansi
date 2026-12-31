package com.amansi.vendormanagement.domain;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

import java.time.Duration;
import java.time.LocalDate;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class BookingSettingsTests {

    private static final LocalDate TODAY = LocalDate.of(2026, 10, 4);

    private static BookingSettings chosen(int visitMinutes, int noticeHours, int party, List<LocalDate> closedDays) {
        return BookingSettings.chosenOn(
            TODAY, true, Duration.ofMinutes(visitMinutes), Duration.ofHours(noticeHours), party, closedDays);
    }

    @Test
    void theUsualSettingsKeepATableTwoHours() {
        assertThat(BookingSettings.usual()).isEqualTo(chosen(120, 2, 20, List.of()));
    }

    @ParameterizedTest
    @CsvSource({"60, 2, 1", "240, 48, 20", "90, 24, 8"})
    void valuesInsideTheLimitsAreKept(int visitMinutes, int noticeHours, int party) {
        var settings = chosen(visitMinutes, noticeHours, party, List.of());

        assertThat(settings.visit()).isEqualTo(Duration.ofMinutes(visitMinutes));
        assertThat(settings.minNotice()).isEqualTo(Duration.ofHours(noticeHours));
        assertThat(settings.largestParty()).isEqualTo(party);
    }

    @ParameterizedTest
    @CsvSource({"30, 2, 20", "100, 2, 20", "270, 2, 20", "120, 1, 20", "120, 49, 20", "120, 2, 0", "120, 2, 21"})
    void valuesOutsideTheLimitsAreRefused(int visitMinutes, int noticeHours, int party) {
        assertThatThrownBy(() -> chosen(visitMinutes, noticeHours, party, List.of()))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void closedDaysGoFromTodayToOneYearAhead() {
        var settings = chosen(120, 2, 20, List.of(TODAY.plusYears(1), TODAY.minusDays(1), TODAY, TODAY));

        assertThat(settings.closedDaysFrom(TODAY)).containsExactly(TODAY, TODAY.plusYears(1));
        assertThat(settings.isClosedOn(TODAY)).isTrue();
        assertThat(settings.isClosedOn(TODAY.minusDays(1))).isFalse();
        assertThatThrownBy(() -> chosen(120, 2, 20, List.of(TODAY.plusYears(1).plusDays(1))))
            .isInstanceOf(IllegalArgumentException.class);
    }
}
