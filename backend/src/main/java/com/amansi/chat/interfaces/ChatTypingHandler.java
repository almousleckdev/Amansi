package com.amansi.chat.interfaces;

import com.amansi.chat.application.TypingService;
import com.amansi.platform.realtime.SocketPrincipal;
import org.springframework.messaging.handler.annotation.DestinationVariable;
import org.springframework.messaging.handler.annotation.MessageMapping;
import org.springframework.messaging.simp.SimpMessageHeaderAccessor;
import org.springframework.stereotype.Controller;

import java.util.UUID;

@Controller
class ChatTypingHandler {

    private final TypingService typing;

    ChatTypingHandler(TypingService typing) {
        this.typing = typing;
    }

    @MessageMapping("/chat/conversations/{conversationId}/typing")
    void typing(@DestinationVariable UUID conversationId, SimpMessageHeaderAccessor headers) {
        if (headers.getUser() instanceof SocketPrincipal principal
                && ChatSocketScope.NAME.equals(principal.identity().scope())) {
            typing.typing(ChatSocketActors.of(principal.identity()), conversationId);
        }
    }
}
