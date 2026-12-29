package com.amansi.chat.application;

import com.amansi.chat.domain.CallNote;
import com.amansi.chat.domain.CallOutcome;
import com.amansi.chat.domain.ChatEvent;
import com.amansi.chat.domain.ChatEventPublisher;
import com.amansi.chat.domain.ConversationRepository;
import com.amansi.chat.domain.Message;
import com.amansi.chat.domain.MessageKind;
import com.amansi.chat.domain.MessageRepository;
import com.amansi.platform.transaction.AfterCommit;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.UUID;

@Service
@NamedInterface
public class ConversationCallLog {

    static final String FALLBACK_TEXT = "Appel vocal";

    private final ConversationRepository conversations;
    private final MessageRepository messages;
    private final ChatEventPublisher events;
    private final ChatOfflinePusher pusher;
    private final AfterCommit afterCommit;
    private final Clock clock;

    ConversationCallLog(
            ConversationRepository conversations, MessageRepository messages, ChatEventPublisher events,
            ChatOfflinePusher pusher, AfterCommit afterCommit, Clock clock) {
        this.conversations = conversations;
        this.messages = messages;
        this.events = events;
        this.pusher = pusher;
        this.afterCommit = afterCommit;
        this.clock = clock;
    }

    @Transactional
    public void append(CallLogEntry entry) {
        var caller = entry.callerSide().partyOf(entry.callerId());
        var conversation = conversations.findByIdForUpdate(entry.conversationId())
            .filter(found -> found.involves(caller));
        if (conversation.isEmpty()) {
            return;
        }
        var now = clock.instant();
        var message = new Message(
            UUID.randomUUID(), entry.conversationId(), conversations.allocateSequence(entry.conversationId(), now), caller,
            entry.callerId(), UUID.randomUUID(), MessageKind.CALL, FALLBACK_TEXT, null, null,
            new CallNote(entry.outcome(), entry.duration()), now, null, null);
        messages.insert(message);
        afterCommit.run(() -> {
            events.publish(ChatEvent.message(conversation.get(), message));
            if (entry.outcome() == CallOutcome.MISSED) {
                pusher.missedCallIfOffline(conversation.get(), caller);
            }
        });
    }
}
