package com.amansi.chat.application;

import com.amansi.chat.domain.CallNote;
import com.amansi.chat.domain.ChatActor;
import com.amansi.chat.domain.ChatEvent;
import com.amansi.chat.domain.ChatEventPublisher;
import com.amansi.chat.domain.Conversation;
import com.amansi.chat.domain.ConversationRepository;
import com.amansi.chat.domain.Message;
import com.amansi.chat.domain.MessageKind;
import com.amansi.chat.domain.MessageRepository;
import com.amansi.platform.transaction.AfterCommit;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.Optional;
import java.util.UUID;

@Component
class ConversationNotes {

    private final ConversationRepository conversations;
    private final MessageRepository messages;
    private final ChatEventPublisher events;
    private final AfterCommit afterCommit;
    private final Clock clock;

    ConversationNotes(
            ConversationRepository conversations, MessageRepository messages, ChatEventPublisher events,
            AfterCommit afterCommit, Clock clock) {
        this.conversations = conversations;
        this.messages = messages;
        this.events = events;
        this.afterCommit = afterCommit;
        this.clock = clock;
    }

    @Transactional(propagation = Propagation.MANDATORY)
    Optional<Conversation> add(
            UUID conversationId, ChatActor author, UUID noteId, MessageKind kind, String body, @Nullable CallNote call) {
        var conversation = conversations.findByIdForUpdate(conversationId).filter(found -> found.involves(author.party()));
        if (conversation.isEmpty() || messages.findByClientMessageId(conversationId, author.party(), noteId).isPresent()) {
            return Optional.empty();
        }
        var now = clock.instant();
        var message = new Message(
            UUID.randomUUID(), conversationId, conversations.allocateSequence(conversationId, now), author.party(),
            author.accountId(), noteId, kind, body, null, null, call, now, null, null);
        messages.insert(message);
        afterCommit.run(() -> events.publish(ChatEvent.message(conversation.get(), message)));
        return conversation;
    }
}
