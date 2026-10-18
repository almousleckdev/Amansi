package com.amansi.platform.realtime;

import java.util.UUID;

public record SocketIdentity(
    String scope, String actorType, UUID accountId, String partyType, UUID partyId, String sessionId) {
}
