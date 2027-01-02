package com.amansi.reviews.domain;

import java.time.LocalTime;

public final class ReviewRequestHours {

    private static final LocalTime MORNING = LocalTime.of(9, 0);
    private static final LocalTime NIGHT = LocalTime.of(21, 0);

    private ReviewRequestHours() {
    }

    public static boolean allow(LocalTime time) {
        return !time.isBefore(MORNING) && time.isBefore(NIGHT);
    }
}
