package com.amansi.notifications.domain;

public enum BookingProgressStage implements ProgressStage {
    TABLE_SOON,
    TIME_TO_LEAVE,
    TABLE_READY,
    CLOSED;

    @Override
    public int percent() {
        return this == TABLE_SOON || this == TIME_TO_LEAVE ? 0 : 100;
    }

    @Override
    public boolean isClosed() {
        return this == CLOSED;
    }

    @Override
    public boolean isUrgent() {
        return this == TIME_TO_LEAVE;
    }
}
