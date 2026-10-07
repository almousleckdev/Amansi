package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.HourlyCell;
import java.util.List;

public record HourReportResponse(int weekday, int hour, long orders) {

    static List<HourReportResponse> of(List<HourlyCell> cells) {
        return cells.stream().map(c -> new HourReportResponse(c.weekday(), c.hour(), c.orders())).toList();
    }
}
