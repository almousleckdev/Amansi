package com.amansi.chat.domain;

import java.util.Collection;
import java.util.Map;
import java.util.UUID;

public interface ParticipantStateRepository {

    ParticipantState stateOf(UUID conversationId, Party party);

    boolean advanceRead(UUID conversationId, Party party, long sequence);

    boolean advanceDelivered(UUID conversationId, Party party, long sequence);

    void clear(UUID conversationId, Party party, long throughSequence, java.time.Instant now);

    Map<UUID, Long> unreadCounts(Party party, Collection<UUID> conversationIds);

    long totalUnread(Party party);
}
