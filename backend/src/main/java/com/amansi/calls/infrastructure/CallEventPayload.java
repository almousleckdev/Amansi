package com.amansi.calls.infrastructure;

import com.amansi.calls.domain.VoiceCall;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

record CallEventPayload(String type, UUID callId, UUID conversationId, String status, @Nullable String endReason) {

    static CallEventPayload of(VoiceCall call) {
        return new CallEventPayload(
            "CALL_CHANGED", call.id(), call.conversationId(), call.status().name(),
            call.endReason() == null ? null : call.endReason().name());
    }
}
