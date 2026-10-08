package com.amansi.chat.domain;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface ConversationRepository {

    boolean insertIfAbsent(Conversation conversation);

    Optional<Conversation> findById(UUID id);

    Optional<Conversation> findByIdForUpdate(UUID id);

    Optional<Conversation> findOfOrder(UUID orderId, ConversationKind kind, Party first, Party second);

    Optional<Conversation> findRestaurantThread(UUID customerId, UUID businessId);

    List<Conversation> findRestaurantThreadsOfCustomer(UUID customerId);

    Optional<Conversation> findSupportOf(Party participant);

    List<Conversation> findOfParty(Party party, int limit);

    List<Conversation> findSupportThreads(boolean onlyWithUnreadForSupport, int limit, int offset);

    long countSupportThreads(boolean onlyWithUnreadForSupport);

    long allocateSequence(UUID conversationId, Instant now);

    boolean suspend(UUID conversationId, Instant now);

    List<Conversation> suspendActiveOfOrderReference(String orderReference, Instant now);
}
