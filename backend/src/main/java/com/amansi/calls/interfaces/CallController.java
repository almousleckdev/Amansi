package com.amansi.calls.interfaces;

import com.amansi.calls.application.CallRoomService;
import com.amansi.calls.application.CallService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping({"/api/v1/customer/calls", "/api/v1/driver/calls"})
public class CallController {

    private final CallActorResolver actors;
    private final CallService calls;
    private final CallRoomService rooms;
    private final CallResponseMapper mapper;

    CallController(CallActorResolver actors, CallService calls, CallRoomService rooms, CallResponseMapper mapper) {
        this.actors = actors;
        this.calls = calls;
        this.rooms = rooms;
        this.mapper = mapper;
    }

    @PostMapping
    public ResponseEntity<CallResponse> start(@Valid @RequestBody StartCallRequest request) {
        var started = calls.start(actors.current(), request.conversationId(), request.clientCallId());
        return ResponseEntity.status(started.repeated() ? HttpStatus.OK : HttpStatus.CREATED)
            .body(mapper.call(started.view()));
    }

    @GetMapping("/active")
    public ResponseEntity<CallResponse> active() {
        return calls.active(actors.current()).map(mapper::call).map(ResponseEntity::ok)
            .orElseGet(() -> ResponseEntity.noContent().build());
    }

    @GetMapping("/availability")
    public CallAvailabilityResponse availability() {
        var availability = calls.availabilityFor(actors.current());
        return new CallAvailabilityResponse(availability.available(), availability.topic());
    }

    @GetMapping("/{callId}")
    public CallResponse get(@PathVariable UUID callId) {
        return mapper.call(calls.get(actors.current(), callId));
    }

    @PostMapping("/{callId}/accept")
    public CallResponse accept(@PathVariable UUID callId) {
        return mapper.accepted(rooms.accept(actors.current(), callId));
    }

    @PostMapping("/{callId}/join-key")
    public JoinKeyResponse joinKey(@PathVariable UUID callId) {
        return mapper.key(rooms.joinKey(actors.current(), callId));
    }

    @PostMapping("/{callId}/reject")
    public CallResponse reject(@PathVariable UUID callId) {
        return mapper.call(calls.reject(actors.current(), callId));
    }

    @PostMapping("/{callId}/hang-up")
    public CallResponse hangUp(@PathVariable UUID callId) {
        return mapper.call(calls.hangUp(actors.current(), callId));
    }
}
