package com.amansi.chat.domain;

import java.util.UUID;

public interface ChatPushNotifier {

    void newMessage(Party recipient, UUID conversationId);
}
