package com.amansi.notifications.domain;

public enum ProgressSubject {
    ORDER,
    BOOKING;

    public String pushType() {
        return name() + "_PROGRESS";
    }

    public String idName() {
        return this == ORDER ? "orderId" : "bookingId";
    }
}
