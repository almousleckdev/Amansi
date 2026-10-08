package com.amansi.chat.domain;

import org.jspecify.annotations.Nullable;

import java.util.List;
import java.util.UUID;

public record ChatEvent(
    ChatEventType type,
    @Nullable UUID conversationId,
    List<Party> audience,
    @Nullable Party subject,
    @Nullable Message message,
    @Nullable Long sequence,
    @Nullable Boolean online) {

    public ChatEvent {
        audience = List.copyOf(audience);
    }

    public static ChatEvent message(Conversation conversation, Message message) {
        return new ChatEvent(
            ChatEventType.MESSAGE, conversation.id(), audienceOf(conversation), message.sender(), message,
            message.sequence(), null);
    }

    public static ChatEvent delivered(Conversation conversation, Party recipient, long sequence) {
        return new ChatEvent(
            ChatEventType.DELIVERED, conversation.id(), List.of(conversation.counterpartOf(recipient)), recipient, null,
            sequence, null);
    }

    public static ChatEvent read(Conversation conversation, Party reader, long sequence) {
        return new ChatEvent(
            ChatEventType.READ, conversation.id(), List.of(conversation.counterpartOf(reader)), reader, null, sequence,
            null);
    }

    public static ChatEvent typing(Conversation conversation, Party typist) {
        return new ChatEvent(
            ChatEventType.TYPING, conversation.id(), List.of(conversation.counterpartOf(typist)), typist, null, null, null);
    }

    public static ChatEvent presence(Conversation conversation, Party who, boolean online) {
        return new ChatEvent(
            ChatEventType.PRESENCE, conversation.id(), List.of(conversation.counterpartOf(who)), who, null, null, online);
    }

    public static ChatEvent ended(Conversation conversation) {
        return new ChatEvent(
            ChatEventType.CONVERSATION_ENDED, conversation.id(), audienceOf(conversation), null, null, null, null);
    }

    private static List<Party> audienceOf(Conversation conversation) {
        return List.of(conversation.first(), conversation.second());
    }
}
