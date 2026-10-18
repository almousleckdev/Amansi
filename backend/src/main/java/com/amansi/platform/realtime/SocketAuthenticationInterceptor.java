package com.amansi.platform.realtime;

import org.springframework.messaging.Message;
import org.springframework.messaging.MessageChannel;
import org.springframework.messaging.MessageDeliveryException;
import org.springframework.messaging.simp.stomp.StompCommand;
import org.springframework.messaging.simp.stomp.StompHeaderAccessor;
import org.springframework.messaging.support.ChannelInterceptor;
import org.springframework.messaging.support.MessageHeaderAccessor;
import org.springframework.stereotype.Component;

import java.util.List;

@Component
class SocketAuthenticationInterceptor implements ChannelInterceptor {

    static final String TICKET_HEADER = "ticket";
    static final int MAX_SUBSCRIPTIONS = 20;

    private static final String REFUSED = "this destination does not exist or is not yours";

    private final SocketTicketService tickets;
    private final SocketRegistry registry;
    private final List<SocketDestinationAuthorizer> authorizers;

    SocketAuthenticationInterceptor(
            SocketTicketService tickets, SocketRegistry registry, List<SocketDestinationAuthorizer> authorizers) {
        this.tickets = tickets;
        this.registry = registry;
        this.authorizers = authorizers;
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
        if (command == StompCommand.DISCONNECT) {
            return message;
        }
        if (command == StompCommand.UNSUBSCRIBE) {
            if (accessor.getSubscriptionId() != null) {
                registry.unsubscribed(accessor.getSessionId(), accessor.getSubscriptionId());
            }
            return message;
        }
        var identity = identityOf(accessor);
        if (!tickets.isCurrent(identity)) {
            registry.terminate(accessor.getSessionId());
            throw new MessageDeliveryException("the session has ended");
        }
        if (command == StompCommand.SUBSCRIBE) {
            subscribe(accessor, identity);
        } else if (command == StompCommand.SEND) {
            requireSendable(accessor, identity);
        }
        return message;
    }

    private void connect(StompHeaderAccessor accessor) {
        var ticket = accessor.getFirstNativeHeader(TICKET_HEADER);
        var identity = ticket == null ? null : tickets.redeem(ticket).orElse(null);
        if (identity == null) {
            throw new MessageDeliveryException("the ticket is invalid or expired");
        }
        accessor.setUser(new SocketPrincipal(identity));
        accessor.getSessionAttributes().put(SocketAttributes.IDENTITY, identity);
        registry.authenticated(accessor.getSessionId(), identity);
    }

    private void subscribe(StompHeaderAccessor accessor, SocketIdentity identity) {
        var destination = accessor.getDestination();
        var subscriptionId = accessor.getSubscriptionId();
        if (destination == null || subscriptionId == null || !mayListenTo(identity, destination)) {
            throw new MessageDeliveryException(REFUSED);
        }
        if (registry.subscribed(accessor.getSessionId(), subscriptionId) > MAX_SUBSCRIPTIONS) {
            registry.terminate(accessor.getSessionId());
            throw new MessageDeliveryException("too many subscriptions");
        }
    }

    private void requireSendable(StompHeaderAccessor accessor, SocketIdentity identity) {
        var destination = accessor.getDestination();
        var sendable = destination != null && authorizers.stream()
            .anyMatch(authorizer -> authorizer.scope().equals(identity.scope()) && authorizer.handlesSend(destination));
        if (!sendable) {
            throw new MessageDeliveryException(REFUSED);
        }
    }

    private boolean mayListenTo(SocketIdentity identity, String destination) {
        var handlers = authorizers.stream()
            .filter(authorizer -> authorizer.scope().equals(identity.scope()) && authorizer.handlesSubscription(destination))
            .toList();
        return !handlers.isEmpty() && handlers.stream().allMatch(authorizer -> authorizer.maySubscribe(identity, destination));
    }

    private static SocketIdentity identityOf(StompHeaderAccessor accessor) {
        var attributes = accessor.getSessionAttributes();
        var identity = attributes == null ? null : attributes.get(SocketAttributes.IDENTITY);
        if (!(identity instanceof SocketIdentity authenticated)) {
            throw new MessageDeliveryException("not authenticated");
        }
        return authenticated;
    }
}
