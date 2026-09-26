package com.amansi.vendormanagement.domain;

import org.junit.jupiter.api.Test;

import java.time.DayOfWeek;
import java.time.Instant;
import java.time.LocalTime;
import java.time.ZoneId;
import java.time.ZoneOffset;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

class OpeningHoursEvaluationTests {

    private static final ZoneId MALI = OperatingZone.MALI;

    private static Instant at(String isoUtc) {
        return Instant.parse(isoUtc);
    }

    private static OpeningHours fridayOnly(String opens, String closes) {
        return new OpeningHours(List.of(new DaySchedule(DayOfWeek.FRIDAY, LocalTime.parse(opens), LocalTime.parse(closes))));
    }

    @Test
    void operatingZoneIsUtcAllYear() {
        assertThat(OperatingZone.MALI.getRules().getOffset(at("2026-09-25T12:00:00Z"))).isEqualTo(ZoneOffset.UTC);
        assertThat(OperatingZone.MALI.getRules().getOffset(at("2026-01-15T12:00:00Z"))).isEqualTo(ZoneOffset.UTC);
    }

    @Test
    void openingMinuteIsInclusiveAndClosingMinuteIsExclusive() {
        var hours = OpeningHours.everyDay(LocalTime.of(8, 0), LocalTime.of(22, 0));

        assertThat(hours.isOpenAt(at("2026-09-25T07:59:00Z"), MALI)).isFalse();
        assertThat(hours.isOpenAt(at("2026-09-25T08:00:00Z"), MALI)).isTrue();
        assertThat(hours.isOpenAt(at("2026-09-25T21:59:00Z"), MALI)).isTrue();
        assertThat(hours.isOpenAt(at("2026-09-25T22:00:00Z"), MALI)).isFalse();
    }

    @Test
    void overnightScheduleIsOpenAfterOpeningAndAfterMidnightUntilClosing() {
        var hours = OpeningHours.everyDay(LocalTime.of(18, 0), LocalTime.of(2, 0));

        assertThat(hours.isOpenAt(at("2026-09-25T17:59:00Z"), MALI)).isFalse();
        assertThat(hours.isOpenAt(at("2026-09-25T18:00:00Z"), MALI)).isTrue();
        assertThat(hours.isOpenAt(at("2026-09-25T23:59:00Z"), MALI)).isTrue();
        assertThat(hours.isOpenAt(at("2026-09-26T00:00:00Z"), MALI)).isTrue();
        assertThat(hours.isOpenAt(at("2026-09-26T01:59:00Z"), MALI)).isTrue();
        assertThat(hours.isOpenAt(at("2026-09-26T02:00:00Z"), MALI)).isFalse();
    }

    @Test
    void overnightScheduleOnASingleDayCarriesIntoTheNextDayOnly() {
        var hours = fridayOnly("22:00", "03:00");

        assertThat(hours.isOpenAt(at("2026-09-25T22:30:00Z"), MALI)).isTrue();
        assertThat(hours.isOpenAt(at("2026-09-26T01:00:00Z"), MALI)).isTrue();
        assertThat(hours.isOpenAt(at("2026-09-26T22:30:00Z"), MALI)).isFalse();
        assertThat(hours.isOpenAt(at("2026-09-27T01:00:00Z"), MALI)).isFalse();
    }

    @Test
    void daysWithoutAScheduleAreClosed() {
        var hours = fridayOnly("09:00", "17:00");

        assertThat(hours.isOpenAt(at("2026-09-25T10:00:00Z"), MALI)).isTrue();
        assertThat(hours.isOpenAt(at("2026-09-26T10:00:00Z"), MALI)).isFalse();
    }

    @Test
    void evaluationUsesTheGivenZoneNotUtc() {
        var hours = OpeningHours.everyDay(LocalTime.of(8, 0), LocalTime.of(22, 0));
        var instant = at("2026-09-25T23:30:00Z");

        assertThat(hours.isOpenAt(instant, MALI)).isFalse();
        assertThat(hours.isOpenAt(instant, ZoneId.of("Asia/Tokyo"))).isTrue();
    }

    @Test
    void nextOpeningIsLaterTodayWhenNotYetOpen() {
        var hours = OpeningHours.everyDay(LocalTime.of(8, 0), LocalTime.of(22, 0));

        assertThat(hours.nextOpeningAfter(at("2026-09-25T07:00:00Z"), MALI)).isEqualTo(at("2026-09-25T08:00:00Z"));
    }

    @Test
    void nextOpeningIsStrictlyAfterTheGivenInstant() {
        var hours = OpeningHours.everyDay(LocalTime.of(8, 0), LocalTime.of(22, 0));

        assertThat(hours.nextOpeningAfter(at("2026-09-25T08:00:00Z"), MALI)).isEqualTo(at("2026-09-26T08:00:00Z"));
    }

    @Test
    void nextOpeningIsTomorrowAfterClosing() {
        var hours = OpeningHours.everyDay(LocalTime.of(8, 0), LocalTime.of(22, 0));

        assertThat(hours.nextOpeningAfter(at("2026-09-25T23:00:00Z"), MALI)).isEqualTo(at("2026-09-26T08:00:00Z"));
    }

    @Test
    void nextOpeningWrapsAroundTheWeek() {
        var hours = fridayOnly("09:00", "17:00");

        assertThat(hours.nextOpeningAfter(at("2026-09-25T18:00:00Z"), MALI)).isEqualTo(at("2026-10-02T09:00:00Z"));
        assertThat(hours.nextOpeningAfter(at("2026-09-25T08:00:00Z"), MALI)).isEqualTo(at("2026-09-25T09:00:00Z"));
    }
}
