package com.amansi.platform.realtime;

import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

final class MutableSocketSessionVerifier implements SocketSessionVerifier {

    private final Map<UUID, String> sessions = new ConcurrentHashMap<>();

    void open(UUID accountId, String sessionId) {
        sessions.put(accountId, sessionId);
    }

    @Override
    public Optional<String> currentSessionId(UUID accountId, String actorType) {
        return Optional.ofNullable(sessions.get(accountId));
    }
}
