package com.amansi.calls.infrastructure;

import com.amansi.calls.domain.CallRole;
import com.amansi.calls.domain.JoinKey;
import com.amansi.calls.domain.RoomPresence;
import com.amansi.calls.domain.VoiceRooms;
import com.amansi.platform.api.ProviderUnavailableException;

import java.util.UUID;

class UnavailableVoiceRooms implements VoiceRooms {

    @Override
    public boolean isAvailable() {
        return false;
    }

    @Override
    public void open(UUID callId) {
        throw notConfigured();
    }

    @Override
    public void close(UUID callId) {
        throw notConfigured();
    }

    @Override
    public RoomPresence presenceIn(UUID callId) {
        throw notConfigured();
    }

    @Override
    public JoinKey joinKey(UUID callId, CallRole role) {
        throw notConfigured();
    }

    private static ProviderUnavailableException notConfigured() {
        return new ProviderUnavailableException("the voice service is not configured");
    }
}
