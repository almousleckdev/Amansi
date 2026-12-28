package com.amansi.calls.domain;

import java.time.Instant;
import java.util.UUID;

public record RoomToClose(UUID callId, Instant dueAt) {
}
