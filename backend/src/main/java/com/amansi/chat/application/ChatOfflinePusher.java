package com.amansi.chat.application;

import com.amansi.chat.domain.ChatPresence;
import com.amansi.chat.domain.ChatPushNotifier;
import com.amansi.chat.domain.Conversation;
import com.amansi.chat.domain.Message;
import org.springframework.stereotype.Component;

@Component
class ChatOfflinePusher {

    private final ChatPresence presence;
    private final ChatPushNotifier notifier;

    ChatOfflinePusher(ChatPresence presence, ChatPushNotifier notifier) {
        this.presence = presence;
        this.notifier = notifier;
    }

    void pushIfOffline(Conversation conversation, Message message) {
        var recipient = conversation.counterpartOf(message.sender());
        if (!recipient.isSupport() && !presence.isOnline(recipient)) {
            notifier.newMessage(recipient, conversation.id());
        }
    }
}
