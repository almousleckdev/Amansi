package com.amansi.notifications.domain;

public enum OrderProgressStage {
    COOKING(20),
    FINDING_RIDER(32),
    RIDER_TO_RESTAURANT(42),
    RIDER_AT_RESTAURANT(52),
    RIDER_COMING(74),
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
