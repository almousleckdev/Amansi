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
    public Optional<String> requestingSessionId(UUID accountId, String actorType) {
        return Optional.ofNullable(sessions.get(accountId));
    }

    @Override
    public boolean isCurrent(UUID accountId, String actorType, String sessionId) {
        return sessionId.equals(sessions.get(accountId));
    }
}
