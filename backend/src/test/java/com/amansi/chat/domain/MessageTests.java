package com.amansi.chat.domain;

import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class MessageTests {

    private static final Party SENDER = Party.customer(UUID.randomUUID());

    private static Message message(MessageKind kind, String body, String imageUrl) {
        return new Message(
            UUID.randomUUID(), UUID.randomUUID(), 1, SENDER, SENDER.id(), UUID.randomUUID(), kind, body, imageUrl,
            Instant.parse("2026-10-08T12:00:00Z"), null, null);
    }

    @Test
    void aTextMessageNeedsSomethingToSay() {
        assertThat(message(MessageKind.TEXT, "Hello", null).body()).isEqualTo("Hello");
        assertThatThrownBy(() -> message(MessageKind.TEXT, null, null)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> message(MessageKind.TEXT, "   ", null)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void anImageMessageNeedsAnImageAndMayHaveACaption() {
        assertThat(message(MessageKind.IMAGE, null, "https://img/1.png").imageUrl()).isEqualTo("https://img/1.png");
        assertThat(message(MessageKind.IMAGE, "look", "https://img/1.png").body()).isEqualTo("look");
        assertThatThrownBy(() -> message(MessageKind.IMAGE, "look", null)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void aMessageIsLimitedToTwoThousandCharacters() {
        assertThat(message(MessageKind.TEXT, "a".repeat(Message.MAX_BODY_LENGTH), null)).isNotNull();
        assertThatThrownBy(() -> message(MessageKind.TEXT, "a".repeat(Message.MAX_BODY_LENGTH + 1), null))
            .isInstanceOf(IllegalArgumentException.class);
    }
}
