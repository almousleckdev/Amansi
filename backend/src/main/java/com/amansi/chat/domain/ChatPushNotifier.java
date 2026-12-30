package com.amansi.chat.domain;

import java.util.UUID;

public interface ChatPushNotifier {

    void newMessage(Party recipient, UUID conversationId);

    void newMessageOnPhones(Party recipient, UUID conversationId);

    void missedCall(Party recipient, UUID conversationId);
}
