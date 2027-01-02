package com.amansi.regulars.application;

import java.time.Duration;

final class RegularRule {

    static final Duration SHOWN = Duration.ofDays(365);
    static final Duration RECENT = Duration.ofDays(90);
    static final int VISITS = 3;

    private RegularRule() {
    }
}
