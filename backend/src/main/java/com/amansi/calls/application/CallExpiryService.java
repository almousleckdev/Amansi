package com.amansi.calls.application;

import com.amansi.calls.domain.CallRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.UUID;

@Service
class CallExpiryService {

    private final CallRepository calls;
    private final CallRecorder recorder;
    private final Clock clock;

    CallExpiryService(CallRepository calls, CallRecorder recorder, Clock clock) {
        this.calls = calls;
        this.recorder = recorder;
        this.clock = clock;
    }

    @Transactional
    public void expire(UUID callId) {
        var now = clock.instant();
        calls.findDueForUpdate(callId, now).ifPresent(call -> recorder.record(call, call.expire(now)));
    }
}
