package com.amansi.chat.application;

import com.amansi.chat.domain.ChatActor;
import com.amansi.chat.domain.Conversation;
import com.amansi.chat.domain.Message;
import com.amansi.chat.domain.ParticipantState;
import com.amansi.chat.domain.ParticipantStateRepository;
import org.springframework.stereotype.Component;

import java.util.List;

@Component
class MessageViewFactory {

    private final ParticipantStateRepository states;

    MessageViewFactory(ParticipantStateRepository states) {
        this.states = states;
    }

    List<MessageView> viewsOf(Conversation conversation, ChatActor actor, List<Message> messages) {
        var counterpartState = states.stateOf(conversation.id(), conversation.counterpartOf(actor.party()));
        return messages.stream().map(message -> viewOf(message, actor, counterpartState)).toList();
    }

    MessageView viewOf(Message message, ChatActor actor, ParticipantState counterpartState) {
        var mine = message.sender().equals(actor.party());
        return new MessageView(message, mine, mine ? statusOf(message.sequence(), counterpartState) : null);
    }

    private static MessageStatus statusOf(long sequence, ParticipantState counterpart) {
        if (sequence <= counterpart.lastReadSequence()) {
            return MessageStatus.READ;
        }
        return sequence <= counterpart.lastDeliveredSequence() ? MessageStatus.DELIVERED : MessageStatus.SENT;
    }
}
