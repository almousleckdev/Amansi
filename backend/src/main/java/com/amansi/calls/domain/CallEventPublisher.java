package com.amansi.calls.domain;

public interface CallEventPublisher {

    void changed(VoiceCall call);
}
