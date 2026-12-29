package com.amansi.identityinfrastructure.domain;

import java.util.UUID;

public record SessionId(SessionSlot slot, String value) {

    private static final String PHONE_PREFIX = "PHONE.";

    public static SessionId openIn(SessionSlot slot) {
        var random = UUID.randomUUID().toString();
        return new SessionId(slot, slot == SessionSlot.PHONE ? PHONE_PREFIX + random : random);
    }

    public static SessionId parse(String value) {
        return new SessionId(value.startsWith(PHONE_PREFIX) ? SessionSlot.PHONE : SessionSlot.MAIN, value);
    }
}
