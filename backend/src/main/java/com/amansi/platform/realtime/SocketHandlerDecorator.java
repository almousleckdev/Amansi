package com.amansi.platform.realtime;

import org.springframework.web.socket.CloseStatus;
import org.springframework.web.socket.WebSocketHandler;
import org.springframework.web.socket.WebSocketSession;
import org.springframework.web.socket.handler.WebSocketHandlerDecorator;

class SocketHandlerDecorator extends WebSocketHandlerDecorator {

    private final SocketRegistry registry;

    SocketHandlerDecorator(WebSocketHandler delegate, SocketRegistry registry) {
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
