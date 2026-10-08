package com.amansi.chat.domain;

public interface ConversationEventRepository {

    void record(ConversationEvent event);
}
