package com.amansi.calls.domain;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface CallRepository {

    boolean insertIfAbsent(VoiceCall call);

    boolean occupy(VoiceCall call);

    void update(VoiceCall call);

    Optional<VoiceCall> findById(UUID id);

    Optional<VoiceCall> findByIdForUpdate(UUID id);

    Optional<VoiceCall> findDueForUpdate(UUID id, Instant now);

    Optional<VoiceCall> findByClientCallId(CallParty caller, UUID clientCallId);

    Optional<VoiceCall> findLiveOf(CallParty party);

    List<UUID> dueIds(Instant now, int limit);

    List<UUID> idsToCheck(Instant now, Instant absentBefore, int limit);

    void scheduleRoomClose(UUID callId, Instant dueAt);

    List<RoomToClose> roomsToClose(Instant now, int limit);

    void roomClosed(RoomToClose room);

    List<UUID> liveIdsOfOrder(String orderReference);
}
