package com.amansi.driveridentity.domain;

import com.amansi.platform.api.DomainException;
import org.junit.jupiter.api.Test;

import java.time.Instant;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class DriverSubmissionStateTests {

    private static final Instant NOW = Instant.parse("2024-01-01T00:00:00Z");

    @Test
    void submittingANotYetSubmittedStateMarksItSubmitted() {
        var state = DriverSubmissionState.notSubmitted().submit(NOW);

        assertThat(state.submitted()).isTrue();
        assertThat(state.submittedAt()).isEqualTo(NOW);
    }

    @Test
    void submittingAnAlreadySubmittedStateThrows() {
        var state = DriverSubmissionState.notSubmitted().submit(NOW);

        assertThatThrownBy(() -> state.submit(NOW))
            .isInstanceOf(DomainException.class)
            .hasMessageContaining("already been submitted");
    }
}
