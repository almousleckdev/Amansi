package com.amansi.calls.domain;

public final class CallTopic {

    public static final String PREFIX = "/topic/calls.party.";

    private CallTopic() {
    }

    public static String of(CallParty party) {
        return PREFIX + party.role().name() + "." + party.id();
    }
}
