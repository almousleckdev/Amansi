package com.amansi.calls.application;

import com.amansi.calls.domain.CallRepository;
import com.amansi.calls.domain.VoiceCall;
import com.amansi.calls.domain.VoiceRooms;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;
import java.util.UUID;

@Service
public class CallPresenceService {

    private final CallRepository calls;
    private final CallRecorder recorder;
    private final VoiceRooms rooms;
    private final CallProperties properties;
    private final TransactionTemplate transaction;
    private final Clock clock;

    CallPresenceService(
            CallRepository calls, CallRecorder recorder, VoiceRooms rooms, CallProperties properties,
            TransactionTemplate transaction, Clock clock) {
        this.calls = calls;
        this.recorder = recorder;
        this.rooms = rooms;
        this.properties = properties;
        this.transaction = transaction;
        this.clock = clock;
    }

    public void refresh(UUID callId) {
        if (calls.findById(callId).filter(VoiceCall::isJoinable).isEmpty()) {
            return;
        }
        var askedAt = clock.instant();
        var presence = rooms.presenceIn(callId);
        transaction.executeWithoutResult(status -> calls.findByIdForUpdate(callId)
            .ifPresent(call -> recorder.record(call, call.seen(presence, askedAt, properties.limits()))));
    }
}
