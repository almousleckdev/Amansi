package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.application.DriverDaySummaryView;
import com.amansi.sharedkernel.Money;

public record DaySummaryResponse(int deliveries, Money earning, long onlineSeconds) {

    static DaySummaryResponse from(DriverDaySummaryView view) {
        return new DaySummaryResponse(view.deliveries(), view.earning(), view.onlineSeconds());
    }
}
