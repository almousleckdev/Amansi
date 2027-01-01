package com.amansi.promotions.domain;

import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.time.YearMonth;
import java.time.ZoneId;

import static org.assertj.core.api.Assertions.assertThat;

class BudgetMonthTests {

    @Test
    void aMonthStartsAndEndsAtMidnightInTheOperatingZone() {
        var month = BudgetMonth.at(Instant.parse("2027-01-31T23:30:00Z"), ZoneId.of("Africa/Lagos"));

        assertThat(month.month()).isEqualTo(YearMonth.of(2027, 2));
        assertThat(month.from()).isEqualTo(Instant.parse("2027-01-31T23:00:00Z"));
        assertThat(month.until()).isEqualTo(Instant.parse("2027-02-28T23:00:00Z"));
    }
}
