package com.amansi.chat.domain;

public record ChatSocketIdentity(ChatActor actor, String actorType, String sessionId) {
}
