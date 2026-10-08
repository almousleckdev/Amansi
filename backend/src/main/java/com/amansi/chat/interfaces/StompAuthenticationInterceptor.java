package com.amansi.chat.interfaces;

import com.amansi.chat.application.ChatTicketService;
import com.amansi.chat.domain.ChatSocketIdentity;
import org.springframework.messaging.Message;
import org.springframework.messaging.MessageChannel;
import org.springframework.messaging.MessageDeliveryException;
import org.springframework.messaging.simp.stomp.StompCommand;
import org.springframework.messaging.simp.stomp.StompHeaderAccessor;
import org.springframework.messaging.support.ChannelInterceptor;
import org.springframework.messaging.support.MessageHeaderAccessor;
import org.springframework.stereotype.Component;

@Component
class StompAuthenticationInterceptor implements ChannelInterceptor {

    static final String TICKET_HEADER = "ticket";
    static final String APPLICATION_PREFIX = "/app/chat/";

    private final ChatTicketService tickets;
    private final ChatSocketRegistry registry;

    StompAuthenticationInterceptor(ChatTicketService tickets, ChatSocketRegistry registry) {
        this.tickets = tickets;
        this.registry = registry;
    }

    @Override
    public Message<?> preSend(Message<?> message, MessageChannel channel) {
        var accessor = MessageHeaderAccessor.getAccessor(message, StompHeaderAccessor.class);
        if (accessor == null || accessor.getCommand() == null) {
            return message;
        }
        var command = accessor.getCommand();
        if (command == StompCommand.CONNECT) {
            connect(accessor);
            return message;
        }
        if (command == StompCommand.DISCONNECT || command == StompCommand.UNSUBSCRIBE) {
            return message;
        }
        var identity = identityOf(accessor);
        if (!tickets.sessionIsCurrent(identity)) {
            registry.terminate(accessor.getSessionId());
            throw new MessageDeliveryException("the session has ended");
        }
        if (command == StompCommand.SUBSCRIBE) {
            requireOwnTopic(accessor, identity);
        } else if (command == StompCommand.SEND) {
            requireChatDestination(accessor);
        }
        return message;
    }

    private void connect(StompHeaderAccessor accessor) {
        var ticket = accessor.getFirstNativeHeader(TICKET_HEADER);
        var identity = ticket == null ? null : tickets.redeem(ticket).orElse(null);
        if (identity == null) {
            throw new MessageDeliveryException("the chat ticket is invalid or expired");
        }
        accessor.setUser(new ChatSocketPrincipal(identity));
        accessor.getSessionAttributes().put(ChatSocketAttributes.IDENTITY, identity);
        registry.authenticated(accessor.getSessionId(), identity);
    }

    private static ChatSocketIdentity identityOf(StompHeaderAccessor accessor) {
        var attributes = accessor.getSessionAttributes();
        var identity = attributes == null ? null : attributes.get(ChatSocketAttributes.IDENTITY);
        if (!(identity instanceof ChatSocketIdentity authenticated)) {
            throw new MessageDeliveryException("not authenticated");
        }
        return authenticated;
    }

    private static void requireOwnTopic(StompHeaderAccessor accessor, ChatSocketIdentity identity) {
        if (!identity.actor().party().topic().equals(accessor.getDestination())) {
            throw new MessageDeliveryException("this destination is not yours");
        }
    }

    private static void requireChatDestination(StompHeaderAccessor accessor) {
        var destination = accessor.getDestination();
        if (destination == null || !destination.startsWith(APPLICATION_PREFIX)) {
            throw new MessageDeliveryException("this destination does not exist");
        }
    }
}
