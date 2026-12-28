package com.amansi.chat.domain;

import org.jspecify.annotations.Nullable;

import java.time.Duration;

public record CallNote(CallOutcome outcome, @Nullable Duration duration) {

    public CallNote {
        if ((outcome == CallOutcome.ANSWERED) != (duration != null)) {
            throw new IllegalArgumentException("an answered call, and only an answered call, has a duration");
        }
        if (duration != null && duration.isNegative()) {
            throw new IllegalArgumentException("a call cannot last less than nothing");
        }
    }
}
