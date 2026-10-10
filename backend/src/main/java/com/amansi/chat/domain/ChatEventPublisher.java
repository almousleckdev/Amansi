package com.amansi.chat.domain;

public interface ChatEventPublisher {
    void publish(ChatEvent event);
}
