package com.amansi.platform.realtime;

import java.util.Optional;
import java.util.UUID;

public interface SocketSessionVerifier {

    Optional<String> requestingSessionId(UUID accountId, String actorType);

    boolean isCurrent(UUID accountId, String actorType, String sessionId);
}
