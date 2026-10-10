package com.amansi.chat.application;

import com.amansi.chat.domain.ChatActor;
import com.amansi.chat.domain.ChatEvent;
import com.amansi.chat.domain.ChatEventPublisher;
import com.amansi.chat.domain.ChatPresence;
import com.amansi.chat.domain.Conversation;
import com.amansi.chat.domain.ConversationRepository;
import com.amansi.chat.domain.Party;
import org.springframework.stereotype.Service;

@Service
public class PresenceService {

    private static final int CONVERSATION_LIMIT = 200;

    private final ChatPresence presence;
    private final ConversationRepository conversations;
    private final ChatEventPublisher events;

    PresenceService(ChatPresence presence, ConversationRepository conversations, ChatEventPublisher events) {
        this.presence = presence;
        this.conversations = conversations;
        this.events = events;
    }

    public void connected(ChatActor actor, String socketSessionId) {
        if (!actor.party().isSupport() && presence.connected(actor.party(), socketSessionId)) {
            announce(actor.party(), true);
        }
    }

    public void disconnected(ChatActor actor, String socketSessionId) {
        if (!actor.party().isSupport() && presence.disconnected(actor.party(), socketSessionId)) {
            announce(actor.party(), false);
        }
    }

    public void alive(ChatActor actor, String socketSessionId) {
        if (!actor.party().isSupport()) {
            presence.alive(actor.party(), socketSessionId);
        }
    }

    private void announce(Party party, boolean online) {
        conversations.findOfParty(party, CONVERSATION_LIMIT).stream()
            .filter(Conversation::isActive)
            .forEach(conversation -> events.publish(ChatEvent.presence(conversation, party, online)));
    }
}
