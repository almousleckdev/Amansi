package com.amansi.chat.application;

import com.amansi.chat.domain.ChatPresence;
import com.amansi.chat.domain.ChatPushNotifier;
import com.amansi.chat.domain.Conversation;
import com.amansi.chat.domain.Message;
import com.amansi.chat.domain.Party;
import com.amansi.chat.domain.PartyRole;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;

@Component
class ChatOfflinePusher {

    private static final Logger LOG = LoggerFactory.getLogger(ChatOfflinePusher.class);

    private final ChatPresence presence;
    private final ChatPushNotifier notifier;

    ChatOfflinePusher(ChatPresence presence, ChatPushNotifier notifier) {
        this.presence = presence;
        this.notifier = notifier;
    }

    void pushIfOffline(Conversation conversation, Message message) {
        var recipient = conversation.counterpartOf(message.sender());
        if (recipient.isSupport()) {
            return;
        }
        if (presence.isOnline(recipient) && recipient.role() == PartyRole.VENDOR) {
            notifier.newMessageOnPhones(recipient, conversation.id());
            return;
        }
        if (presence.isOnline(recipient)) {
            LOG.info("chat push skipped, {} {} is connected and gets the message live", recipient.role(), recipient.id());
            return;
        }
        notifier.newMessage(recipient, conversation.id());
    }

    void missedCallIfOffline(Conversation conversation, Party caller) {
        var callee = conversation.counterpartOf(caller);
        if (!presence.isOnline(callee)) {
            notifier.missedCall(callee, conversation.id());
        }
    }
}
