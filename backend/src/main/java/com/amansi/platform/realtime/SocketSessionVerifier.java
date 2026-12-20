package com.amansi.platform.realtime;

import java.util.Optional;
import java.util.UUID;

public interface SocketSessionVerifier {

    Optional<String> currentSessionId(UUID accountId, String actorType);
}
