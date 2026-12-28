package com.amansi.calls.infrastructure;

import com.amansi.calls.domain.CallEventPublisher;
import com.amansi.calls.domain.CallTopic;
import com.amansi.calls.domain.VoiceCall;
import com.amansi.platform.realtime.RealtimeBroadcaster;
import org.springframework.stereotype.Component;
import tools.jackson.databind.ObjectMapper;

import java.util.List;

@Component
class RealtimeCallEventPublisher implements CallEventPublisher {

    private final RealtimeBroadcaster broadcaster;
    private final ObjectMapper json;

    RealtimeCallEventPublisher(RealtimeBroadcaster broadcaster, ObjectMapper json) {
        this.broadcaster = broadcaster;
        this.json = json;
    }

    @Override
    public void changed(VoiceCall call) {
        broadcaster.broadcast(
            List.of(CallTopic.of(call.caller()), CallTopic.of(call.callee())),
            json.writeValueAsString(CallEventPayload.of(call)));
    }
}
