package com.amansi.notifications.domain;

public enum OrderProgressStage {
    COOKING(20),
    FINDING_RIDER(22),
    RIDER_TO_RESTAURANT(24),
    RIDER_AT_RESTAURANT(50),
    RIDER_COMING(76),
    RIDER_ARRIVED(100),
    CLOSED(100);

    private final int percent;

    OrderProgressStage(int percent) {
        this.percent = percent;
    }

    public int percent() {
        return percent;
    }
}
