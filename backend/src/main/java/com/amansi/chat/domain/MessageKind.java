package com.amansi.chat.domain;

public enum MessageKind {
    TEXT,
    IMAGE,
    VOICE,
    CALL,
    TABLE_CHANGED;

    public boolean isWrittenByThePlatform() {
        return this == CALL || this == TABLE_CHANGED;
    }
}
