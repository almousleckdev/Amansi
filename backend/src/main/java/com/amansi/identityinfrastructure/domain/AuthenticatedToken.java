package com.amansi.identityinfrastructure.domain;

import java.util.UUID;

public record AuthenticatedToken(UUID accountId, ActorType actorType, TokenPurpose purpose) {
}
