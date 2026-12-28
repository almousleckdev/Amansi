package com.amansi.chat.application;

import com.amansi.chat.domain.ChatActor;
import com.amansi.chat.domain.Conversation;
import com.amansi.chat.domain.ConversationKind;
import com.amansi.chat.domain.ConversationRepository;
import com.amansi.chat.domain.PartyDirectory;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.PhoneNumber;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Objects;
import java.util.Optional;
import java.util.UUID;

@Service
@NamedInterface
public class ConversationCallAccess {

    private final ConversationRepository conversations;
    private final ConversationAccessPolicy policy;
    private final PartyDirectory directory;

    ConversationCallAccess(
            ConversationRepository conversations, ConversationAccessPolicy policy, PartyDirectory directory) {
        this.conversations = conversations;
        this.policy = policy;
        this.directory = directory;
    }

    public CallableConversation requireCallable(UUID conversationId, ConversationSide side, UUID participantId) {
        var actor = new ChatActor(side.partyOf(participantId), participantId);
        var conversation = withRider(conversationId)
            .filter(found -> found.involves(actor.party()))
            .orElseThrow(ConversationCallAccess::notFound);
        var access = policy.accessOf(conversation, actor);
        if (!access.canSend()) {
            throw access.refusal();
        }
        return new CallableConversation(
            conversationId, Objects.requireNonNull(conversation.orderReference()), conversation.first().id(),
            conversation.second().id());
    }

    public boolean stillCallable(UUID conversationId) {
        return withRider(conversationId)
            .map(conversation -> policy.accessOf(conversation, ChatActor.customer(conversation.first().id())).canSend())
            .orElse(false);
    }

    public CallCounterpart counterpartOf(UUID conversationId, ConversationSide viewer) {
        var conversation = withRider(conversationId).orElseThrow(ConversationCallAccess::notFound);
        var counterpart = viewer == ConversationSide.CUSTOMER ? conversation.second() : conversation.first();
        var profile = Objects.requireNonNull(directory.profilesOf(List.of(counterpart)).get(counterpart));
        return new CallCounterpart(
            profile.displayName(), profile.avatarUrl(),
            directory.phoneNumberOf(counterpart).map(PhoneNumber::hidden).orElse(null));
    }

    private Optional<Conversation> withRider(UUID conversationId) {
        return conversations.findById(conversationId)
            .filter(conversation -> conversation.kind() == ConversationKind.CUSTOMER_RIDER);
    }

    private static ResourceNotFoundException notFound() {
        return new ResourceNotFoundException("conversation not found");
    }
}
