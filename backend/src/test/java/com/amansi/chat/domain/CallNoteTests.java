package com.amansi.chat.domain;

import org.junit.jupiter.api.Test;

import java.time.Duration;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class CallNoteTests {

    @Test
    void onlyAnAnsweredCallHasADuration() {
        assertThat(new CallNote(CallOutcome.ANSWERED, Duration.ofSeconds(92)).duration()).hasSeconds(92);
        assertThat(new CallNote(CallOutcome.MISSED, null).duration()).isNull();
        assertThatThrownBy(() -> new CallNote(CallOutcome.MISSED, Duration.ofSeconds(1)))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new CallNote(CallOutcome.ANSWERED, null)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void aCallNeverLastsLessThanNothing() {
        assertThat(new CallNote(CallOutcome.ANSWERED, Duration.ZERO).duration()).isZero();
        assertThatThrownBy(() -> new CallNote(CallOutcome.ANSWERED, Duration.ofMillis(-1)))
            .isInstanceOf(IllegalArgumentException.class);
    }
}
