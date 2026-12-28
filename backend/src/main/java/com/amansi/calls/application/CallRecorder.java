package com.amansi.calls.application;

import com.amansi.calls.domain.CallRepository;
import com.amansi.calls.domain.VoiceCall;
import com.amansi.chat.application.CallLogEntry;
import com.amansi.chat.application.ConversationCallLog;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

@Component
class CallRecorder {

    private final CallRepository calls;
    private final ConversationCallLog history;
    private final CallAnnouncer announcer;

    CallRecorder(CallRepository calls, ConversationCallLog history, CallAnnouncer announcer) {
        this.calls = calls;
        this.history = history;
        this.announcer = announcer;
    }

    @Transactional(propagation = Propagation.MANDATORY)
    public VoiceCall record(VoiceCall before, VoiceCall after) {
        if (after == before) {
            return after;
        }
        calls.update(after);
        announcer.changed(after);
        if (!after.isLive()) {
            if (after.hadRoom()) {
                calls.scheduleRoomClose(after.id(), after.endedAt());
            }
            history.append(new CallLogEntry(
                after.conversationId(), ConversationSides.of(after.caller()), after.caller().id(),
                after.outcome(), after.duration().orElse(null)));
        }
        return after;
    }
}
