package com.amansi.storefront.domain;

import java.time.Instant;
import java.time.LocalTime;
import java.time.ZoneId;

public final class NewsHours {

    private static final LocalTime FIRST = LocalTime.of(9, 0);
    private static final LocalTime OVER = LocalTime.of(20, 0);

    private NewsHours() {
    }

    public static boolean include(Instant moment, ZoneId zone) {
        var time = moment.atZone(zone).toLocalTime();
        return !time.isBefore(FIRST) && time.isBefore(OVER);
    }
}
