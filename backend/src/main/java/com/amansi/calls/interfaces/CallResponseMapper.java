package com.amansi.calls.interfaces;

import com.amansi.calls.application.AcceptedCall;
import com.amansi.calls.application.CallView;
import com.amansi.calls.domain.JoinKey;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.time.Duration;

@Component
class CallResponseMapper {

    private final Clock clock;

    CallResponseMapper(Clock clock) {
        this.clock = clock;
    }

    CallResponse call(CallView view) {
        return call(view, null);
    }

    CallResponse accepted(AcceptedCall accepted) {
        return call(accepted.view(), accepted.joinKey());
    }

    JoinKeyResponse key(JoinKey key) {
        return new JoinKeyResponse(key.url(), key.token(), key.expiresAt());
    }

    private CallResponse call(CallView view, @Nullable JoinKey joinKey) {
        var call = view.call();
        return new CallResponse(
            call.id(), call.conversationId(), view.outgoing() ? "OUTGOING" : "INCOMING", call.status().name(),
            call.endReason() == null ? null : call.endReason().name(), view.counterpart().displayName(),
            view.counterpart().avatarUrl(), view.counterpart().hiddenPhoneNumber(), call.createdAt(), call.connectedAt(),
            call.endedAt(), call.deadlineAt(), clock.instant(), call.duration().map(Duration::toMillis).orElse(null),
            call.absentSince() != null, joinKey == null ? null : key(joinKey));
    }
}
