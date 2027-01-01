package com.amansi.chat.application;

import com.amansi.chat.domain.BookingChatContextProvider;
import com.amansi.chat.domain.ChatActor;
import com.amansi.chat.domain.ChatPresence;
import com.amansi.chat.domain.Conversation;
import com.amansi.chat.domain.MessageRepository;
import com.amansi.chat.domain.Party;
import com.amansi.chat.domain.PartyDirectory;
import com.amansi.chat.domain.PartyProfile;
import com.amansi.chat.domain.ParticipantStateRepository;
import org.springframework.stereotype.Component;

import java.util.List;

@Component
class ConversationViewAssembler {

    private final PartyDirectory directory;
    private final MessageRepository messages;
    private final ParticipantStateRepository states;
    private final ChatPresence presence;
    private final ConversationAccessPolicy policy;
    private final BookingChatContextProvider bookings;

    ConversationViewAssembler(
            PartyDirectory directory, MessageRepository messages, ParticipantStateRepository states,
            ChatPresence presence, ConversationAccessPolicy policy, BookingChatContextProvider bookings) {
        this.directory = directory;
        this.messages = messages;
        this.states = states;
        this.presence = presence;
        this.policy = policy;
        this.bookings = bookings;
    }

    List<ConversationView> assemble(ChatActor actor, List<Conversation> conversations) {
        if (conversations.isEmpty()) {
            return List.of();
        }
        var ids = conversations.stream().map(Conversation::id).toList();
        var counterparts = conversations.stream().map(conversation -> conversation.counterpartOf(actor.party())).distinct().toList();
        var profiles = directory.profilesOf(counterparts);
        var latest = messages.lastOf(ids);
        var unread = states.unreadCounts(actor.party(), ids);
        return conversations.stream().map(conversation -> {
            var counterpart = conversation.counterpartOf(actor.party());
            return new ConversationView(
                conversation, profiles.getOrDefault(counterpart, fallbackProfile(counterpart)), isOnline(counterpart),
                latest.get(conversation.id()), unread.getOrDefault(conversation.id(), 0L),
                policy.accessOf(conversation, actor), null);
        }).toList();
    }

    ConversationView assembleOne(ChatActor actor, Conversation conversation) {
        var view = assemble(actor, List.of(conversation)).getFirst();
        return conversation.isRestaurantThread()
            ? view.about(bookings.nextOpenBetween(conversation.first().id(), conversation.second().id()).orElse(null))
            : view;
    }

    private boolean isOnline(Party counterpart) {
        return counterpart.isSupport() || presence.isOnline(counterpart);
    }

    private static PartyProfile fallbackProfile(Party party) {
        return new PartyProfile(party, party.isSupport() ? "Naddina Support" : party.role().name(), null);
    }
}
