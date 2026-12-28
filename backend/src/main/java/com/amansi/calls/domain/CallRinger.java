package com.amansi.calls.domain;

public interface CallRinger {

    boolean canRing(CallParty party);

    void ring(VoiceCall call);

    void stopRinging(VoiceCall call);
}
