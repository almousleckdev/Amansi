package com.amansi.chat.domain;

import java.util.Collection;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

public interface MessageRepository {

    void insert(Message message);

    Optional<Message> findByClientMessageId(UUID conversationId, Party sender, UUID clientMessageId);

    List<Message> before(UUID conversationId, long beforeSequence, long visibleAfterSequence, int limit);

    List<Message> after(UUID conversationId, long afterSequence, int limit);

    Map<UUID, Message> lastOf(Collection<UUID> conversationIds);
}
