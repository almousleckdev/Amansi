package com.amansi.vendormanagement.domain;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

import java.util.stream.Stream;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class TableRangeTests {

    @ParameterizedTest
    @CsvSource({"0,5", "5,4", "990,1000", "1,201"})
    void refusesNumbersOutsideTheLimits(int first, int last) {
        assertThatThrownBy(() -> new TableRange(first, last, 4, null)).isInstanceOf(IllegalArgumentException.class);
    }

    @ParameterizedTest
    @CsvSource({"7,7", "1,200", "800,999"})
    void acceptsUpToTwoHundredTables(int first, int last) {
        assertThatCode(() -> new TableRange(first, last, 4, null)).doesNotThrowAnyException();
    }

    @Test
    void everyCodeIsDifferent() {
        assertThat(Stream.generate(TableCode::random).limit(1000).distinct()).hasSize(1000);
    }
}
