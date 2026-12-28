package com.amansi.calls.domain;

import java.time.Duration;

public record CallLimits(Duration ring, Duration connect, Duration longest, Duration absence) {
}
