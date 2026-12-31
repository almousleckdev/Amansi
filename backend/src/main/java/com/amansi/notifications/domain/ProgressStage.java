package com.amansi.notifications.domain;

public interface ProgressStage {

    String name();

    int percent();

    default boolean isClosed() {
        return false;
    }

    default boolean isUrgent() {
        return false;
    }
}
