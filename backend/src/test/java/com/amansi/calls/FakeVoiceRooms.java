package com.amansi.calls;

import com.amansi.calls.domain.CallRole;
import com.amansi.calls.domain.JoinKey;
import com.amansi.calls.domain.RoomPresence;
import com.amansi.calls.domain.VoiceRooms;
import com.amansi.platform.api.ProviderUnavailableException;

import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.CopyOnWriteArrayList;

public class FakeVoiceRooms implements VoiceRooms {

    private final Set<UUID> open = ConcurrentHashMap.newKeySet();
    private final List<UUID> closed = new CopyOnWriteArrayList<>();
    private final Map<UUID, Map<CallRole, Instant>> people = new ConcurrentHashMap<>();
    private volatile boolean down;
    private volatile boolean configured = true;
    private volatile Runnable whileOpening = () -> { };

    public void reset() {
        open.clear();
        closed.clear();
        people.clear();
        down = false;
        configured = true;
        whileOpening = () -> { };
    }

    public void withoutSettings() {
        configured = false;
    }

    public void goDown() {
        down = true;
    }

    public void comeBack() {
        down = false;
    }

    public void answerTooLate() {
        whileOpening = () -> {
            throw new ProviderUnavailableException("the voice service did not answer");
        };
    }

    public void finishOpening(UUID callId) {
        open.add(callId);
    }

    public void whileOpening(Runnable action) {
        whileOpening = action;
    }

    public void arrive(UUID callId, CallRole role, Instant since) {
        people.computeIfAbsent(callId, id -> new ConcurrentHashMap<>()).put(role, since);
    }

    public void leave(UUID callId, CallRole role) {
        people.getOrDefault(callId, new ConcurrentHashMap<>()).remove(role);
    }

    public boolean isOpen(UUID callId) {
        return open.contains(callId);
    }

    public boolean wasClosed(UUID callId) {
        return closed.contains(callId);
    }

    @Override
    public boolean isAvailable() {
        return configured;
    }

    @Override
    public void open(UUID callId) {
        requireUp();
        whileOpening.run();
        open.add(callId);
    }

    @Override
    public void close(UUID callId) {
        requireUp();
        open.remove(callId);
        people.remove(callId);
        closed.add(callId);
    }

    @Override
    public RoomPresence presenceIn(UUID callId) {
        requireUp();
        var present = people.getOrDefault(callId, Map.of());
        return new RoomPresence(present.get(CallRole.CUSTOMER), present.get(CallRole.RIDER));
    }

    @Override
    public JoinKey joinKey(UUID callId, CallRole role) {
        return new JoinKey("wss://fake", "key-for-" + role + "-" + callId, Instant.now().plusSeconds(60));
    }

    private void requireUp() {
        if (down) {
            throw new ProviderUnavailableException("the voice service did not answer");
        }
    }
}
