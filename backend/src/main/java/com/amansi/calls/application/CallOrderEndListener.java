package com.amansi.calls.application;

import com.amansi.calls.domain.CallEndReason;
import com.amansi.calls.domain.CallRepository;
import com.amansi.cartordering.application.OrderStatusChanged;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

import java.time.Clock;

@Component
class CallOrderEndListener {

    private final CallRepository calls;
    private final CallRecorder recorder;
    private final Clock clock;

    CallOrderEndListener(CallRepository calls, CallRecorder recorder, Clock clock) {
        this.calls = calls;
        this.recorder = recorder;
        this.clock = clock;
    }

    @ApplicationModuleListener
    void on(OrderStatusChanged event) {
        if (!event.status().isFinal()) {
            return;
        }
        for (var callId : calls.liveIdsOfOrder(event.reference())) {
            calls.findByIdForUpdate(callId)
                .ifPresent(call -> recorder.record(call, call.end(CallEndReason.ORDER_ENDED, clock.instant())));
        }
    }
}
