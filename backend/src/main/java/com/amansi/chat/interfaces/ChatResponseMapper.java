package com.amansi.chat.interfaces;

import com.amansi.chat.application.ChatEndedException;
import com.amansi.chat.application.ConversationView;
import com.amansi.chat.application.MessagePageView;
import com.amansi.chat.application.MessageView;
import com.amansi.chat.application.RiderNotAssignedException;
import com.amansi.chat.application.ChatTicket;
import com.amansi.platform.realtime.RealtimeEndpoint;
import com.amansi.chat.domain.ChatImage;
import com.amansi.chat.domain.ChatVoiceUpload;
import org.springframework.stereotype.Component;

@Component
class ChatResponseMapper {

    MessageResponse message(MessageView view) {
        var message = view.message();
        var voice = message.voice();
        var call = message.call();
        return new MessageResponse(
            message.id(), message.conversationId(), message.sequence(), message.sender().role().name(), view.mine(),
            message.kind().name(), message.body(), message.imageUrl(),
            voice == null ? null : voice.url(), voice == null ? null : voice.duration().toMillis(),
            call == null ? null : call.outcome().name(),
            call == null || call.duration() == null ? null : call.duration().toMillis(),
            message.createdAt(), message.clientMessageId(),
            view.status() == null ? null : view.status().name(), message.orderReference());
    }

    MessagePageResponse page(MessagePageView page) {
        return new MessagePageResponse(page.items().stream().map(this::message).toList(), page.hasMore());
    }

    ConversationResponse conversation(ConversationView view) {
        var conversation = view.conversation();
        var counterpart = new ChatPartyResponse(
            view.counterpart().party().role().name(), view.counterpart().displayName(), view.counterpart().avatarUrl(),
            view.counterpartOnline());
        var lastMessage = view.lastMessage() == null
            ? null
            : message(new MessageView(view.lastMessage(), false, null));
        return new ConversationResponse(
            conversation.id(), conversation.kind().name(), conversation.orderId(), conversation.orderReference(),
            ChatEndedException.CODE.equals(view.access().blockedCode()) ? "ENDED" : "ACTIVE", view.access().canSend(),
            view.access().blockedCode(), blockedMessage(view.access().blockedCode()), counterpart, lastMessage,
            view.unread(), conversation.lastSequence(), conversation.lastMessageAt(),
            view.booking() == null ? null : ChatBookingResponse.from(view.booking()));
    }

    TicketResponse ticket(ChatTicket ticket) {
        return new TicketResponse(ticket.ticket(), ticket.expiresInSeconds(), RealtimeEndpoint.PATH, ticket.partyTopic());
    }

    ChatImageResponse image(ChatImage image) {
        return new ChatImageResponse(image.id(), image.url());
    }

    ChatVoiceResponse voice(ChatVoiceUpload upload) {
        return new ChatVoiceResponse(upload.id(), upload.voice().url(), upload.voice().duration().toMillis());
    }

    private static String blockedMessage(String code) {
        if (code == null) {
            return null;
        }
        return RiderNotAssignedException.CODE.equals(code) ? new RiderNotAssignedException().getMessage() : ChatEndedException.MESSAGE;
    }
}
