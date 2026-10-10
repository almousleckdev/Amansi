package com.amansi.chat.domain;

import java.util.UUID;

public record ParticipantState(
    UUID conversationId, Party party, long lastReadSequence, long lastDeliveredSequence, long clearedThroughSequence) {

    public static ParticipantState untouched(UUID conversationId, Party party) {
        return new ParticipantState(conversationId, party, 0, 0, 0);
    }
}
