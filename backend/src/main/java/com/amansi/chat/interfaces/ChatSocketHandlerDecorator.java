package com.amansi.chat.interfaces;

import org.springframework.web.socket.CloseStatus;
import org.springframework.web.socket.WebSocketHandler;
import org.springframework.web.socket.WebSocketSession;
import org.springframework.web.socket.handler.WebSocketHandlerDecorator;

class ChatSocketHandlerDecorator extends WebSocketHandlerDecorator {

    private final ChatSocketRegistry registry;

    ChatSocketHandlerDecorator(WebSocketHandler delegate, ChatSocketRegistry registry) {
        super(delegate);
        this.registry = registry;
    }

    @Override
    public void afterConnectionEstablished(WebSocketSession session) throws Exception {
        registry.opened(session);
        super.afterConnectionEstablished(session);
    }

    @Override
    public void afterConnectionClosed(WebSocketSession session, CloseStatus closeStatus) throws Exception {
        registry.closed(session.getId());
        super.afterConnectionClosed(session, closeStatus);
    }
}
