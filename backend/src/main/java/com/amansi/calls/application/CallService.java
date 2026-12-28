package com.amansi.calls.application;

import com.amansi.calls.domain.CallEndReason;
import com.amansi.calls.domain.CallParty;
import com.amansi.calls.domain.CallRepository;
import com.amansi.calls.domain.CallRinger;
import com.amansi.calls.domain.CallRole;
import com.amansi.calls.domain.CallTopic;
import com.amansi.calls.domain.VoiceCall;
import com.amansi.calls.domain.VoiceRooms;
import com.amansi.chat.application.CallableConversation;
import com.amansi.chat.application.ConversationCallAccess;
import com.amansi.platform.api.FeatureUnavailableException;
import com.amansi.platform.api.RateLimitedException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.RateLimiter;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;
import java.util.Optional;
import java.util.UUID;
import java.util.function.UnaryOperator;

@Service
public class CallService {

    static final String UNAVAILABLE = "CALLS_UNAVAILABLE";

    private final CallRepository calls;
    private final CallRecorder recorder;
    private final ConversationCallAccess access;
    private final VoiceRooms rooms;
    private final CallRinger ringer;
    private final CallAnnouncer announcer;
    private final CallProperties properties;
    private final RateLimiter rateLimiter;
    private final TransactionTemplate transaction;
    private final Clock clock;

    CallService(
            CallRepository calls, CallRecorder recorder, ConversationCallAccess access, VoiceRooms rooms,
            CallRinger ringer, CallAnnouncer announcer, CallProperties properties, RateLimiter rateLimiter,
            TransactionTemplate transaction, Clock clock) {
        this.calls = calls;
        this.recorder = recorder;
        this.access = access;
        this.rooms = rooms;
        this.ringer = ringer;
        this.announcer = announcer;
        this.properties = properties;
        this.rateLimiter = rateLimiter;
        this.transaction = transaction;
        this.clock = clock;
    }

    public StartedCall start(CallParty caller, UUID conversationId, UUID clientCallId) {
        var existing = calls.findByClientCallId(caller, clientCallId);
        if (existing.isPresent()) {
            return new StartedCall(viewOf(existing.get(), caller), true);
        }
        if (!isAvailable()) {
            throw new FeatureUnavailableException("calls are not available yet", UNAVAILABLE);
        }
        var conversation = access.requireCallable(conversationId, ConversationSides.of(caller), caller.id());
        var callee = calleeOf(conversation, caller);
        if (!ringer.canRing(callee)) {
            throw new CallNotSupportedException();
        }
        requireBothFree(caller, callee);
        requireWithinRateLimit(caller, conversationId);
        var call = VoiceCall.ring(
            conversationId, conversation.orderReference(), caller, callee, clientCallId, clock.instant(),
            properties.limits());
        if (Boolean.TRUE.equals(transaction.<Boolean>execute(status -> place(call)))) {
            return new StartedCall(viewOf(call, caller), false);
        }
        var winner = calls.findByClientCallId(caller, clientCallId).orElseThrow(CallBusyException::new);
        return new StartedCall(viewOf(winner, caller), true);
    }

    @Transactional
    public CallView accept(CallParty actor, UUID callId) {
        return change(actor, callId, call -> access.stillCallable(call.conversationId())
            ? call.accept(actor, clock.instant(), properties.limits())
            : call.end(CallEndReason.ORDER_ENDED, clock.instant()));
    }

    @Transactional
    public CallView reject(CallParty actor, UUID callId) {
        return change(actor, callId, call -> call.reject(actor, clock.instant()));
    }

    @Transactional
    public CallView hangUp(CallParty actor, UUID callId) {
        return change(actor, callId, call -> call.hangUp(actor, clock.instant()));
    }

    @Transactional
    public CallView failToConnect(CallParty actor, UUID callId) {
        return change(actor, callId, call -> call.failToConnect(clock.instant()));
    }

    @Transactional(readOnly = true)
    public CallView get(CallParty actor, UUID callId) {
        return viewOf(ownCall(calls.findById(callId), actor), actor);
    }

    @Transactional(readOnly = true)
    public Optional<CallView> active(CallParty actor) {
        return calls.findLiveOf(actor).map(call -> viewOf(call, actor));
    }

    public CallAvailability availabilityFor(CallParty actor) {
        return new CallAvailability(isAvailable(), CallTopic.of(actor));
    }

    private boolean isAvailable() {
        return properties.enabled() && rooms.isAvailable();
    }

    private boolean place(VoiceCall call) {
        if (!calls.insertIfAbsent(call)) {
            return false;
        }
        if (!calls.occupy(call)) {
            throw new CallBusyException();
        }
        announcer.started(call);
        return true;
    }

    private CallView change(CallParty actor, UUID callId, UnaryOperator<VoiceCall> action) {
        var call = ownCall(calls.findByIdForUpdate(callId), actor);
        return viewOf(recorder.record(call, action.apply(call)), actor);
    }

    private static VoiceCall ownCall(Optional<VoiceCall> call, CallParty actor) {
        return call.filter(found -> found.involves(actor))
            .orElseThrow(() -> new ResourceNotFoundException("call not found"));
    }

    private CallView viewOf(VoiceCall call, CallParty viewer) {
        return new CallView(
            call, call.caller().equals(viewer), access.counterpartOf(call.conversationId(), ConversationSides.of(viewer)));
    }

    private static CallParty calleeOf(CallableConversation conversation, CallParty caller) {
        return caller.role() == CallRole.CUSTOMER
            ? new CallParty(CallRole.RIDER, conversation.riderId())
            : new CallParty(CallRole.CUSTOMER, conversation.customerId());
    }

    private void requireBothFree(CallParty caller, CallParty callee) {
        if (calls.findLiveOf(caller).isPresent() || calls.findLiveOf(callee).isPresent()) {
            throw new CallBusyException();
        }
    }

    private void requireWithinRateLimit(CallParty caller, UUID conversationId) {
        var key = "calls:start:" + caller.role() + ":" + caller.id() + ":" + conversationId;
        if (!rateLimiter.allowRequest(key, properties.startsAllowed(), properties.startsWindow())) {
            throw new RateLimitedException("you called several times already, please wait a few minutes");
        }
    }
}
