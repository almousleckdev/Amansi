package com.amansi.calls.interfaces;

import jakarta.validation.constraints.NotNull;

import java.util.UUID;

public record StartCallRequest(@NotNull UUID conversationId, @NotNull UUID clientCallId) {
}
