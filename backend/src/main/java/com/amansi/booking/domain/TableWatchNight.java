package com.amansi.booking.domain;

import java.time.Instant;
import java.time.LocalTime;
import java.time.ZoneId;

public final class TableWatchNight {

    private static final LocalTime STARTS = LocalTime.of(22, 0);
    private static final LocalTime ENDS = LocalTime.of(8, 0);

    private TableWatchNight() {
    }

    public static boolean isAt(Instant now, ZoneId zone) {
        var time = now.atZone(zone).toLocalTime();
        return !time.isBefore(STARTS) || time.isBefore(ENDS);
    }
}
