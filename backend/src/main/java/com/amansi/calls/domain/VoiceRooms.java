package com.amansi.calls.domain;

import java.util.UUID;

public interface VoiceRooms {

    boolean isAvailable();

    void open(UUID callId);

    void close(UUID callId);

    RoomPresence presenceIn(UUID callId);

    JoinKey joinKey(UUID callId, CallRole role);
}
