package com.amansi.calls.interfaces;

import com.amansi.calls.application.CallPresenceService;
import com.amansi.calls.domain.InvalidRoomEventException;
import com.amansi.calls.domain.RoomEventVerifier;
import com.amansi.platform.api.BoundedBody;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.io.IOException;

@RestController
@RequestMapping("/api/v1/webhooks")
public class LiveKitWebhookController {

    private static final int MAX_BODY_BYTES = 64 * 1024;
    private static final String INVALID_SIGNATURE = "invalid webhook signature";

    private final RoomEventVerifier verifier;
    private final CallPresenceService presence;

    LiveKitWebhookController(RoomEventVerifier verifier, CallPresenceService presence) {
        this.verifier = verifier;
        this.presence = presence;
    }

    @PostMapping("/livekit")
    @ResponseStatus(HttpStatus.OK)
    public void receive(
            HttpServletRequest request, @RequestHeader(value = "Authorization", required = false) String authorization)
            throws IOException {
        var body = BoundedBody.read(request, MAX_BODY_BYTES);
        if (authorization == null) {
            throw new IllegalArgumentException(INVALID_SIGNATURE);
        }
        try {
            verifier.callIn(body, authorization).ifPresent(presence::refresh);
        } catch (InvalidRoomEventException invalid) {
            throw new IllegalArgumentException(INVALID_SIGNATURE);
        }
    }
}
