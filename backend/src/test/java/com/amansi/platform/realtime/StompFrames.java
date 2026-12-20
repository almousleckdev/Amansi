package com.amansi.platform.realtime;

import org.springframework.messaging.Message;
import org.springframework.messaging.simp.stomp.StompCommand;
import org.springframework.messaging.simp.stomp.StompHeaderAccessor;
import org.springframework.messaging.support.MessageBuilder;

import java.util.HashMap;

final class StompFrames {

    private StompFrames() {
    }

    static Message<byte[]> connect(String socketSessionId, String ticket) {
        var accessor = StompHeaderAccessor.create(StompCommand.CONNECT);
        accessor.setLeaveMutable(true);
        accessor.setSessionId(socketSessionId);
        accessor.setSessionAttributes(new HashMap<>());
        if (ticket != null) {
            accessor.addNativeHeader(SocketAuthenticationInterceptor.TICKET_HEADER, ticket);
        }
        return MessageBuilder.createMessage(new byte[0], accessor.getMessageHeaders());
    }

    static Message<byte[]> subscribe(String socketSessionId, SocketIdentity identity, String subscriptionId, String destination) {
        var accessor = StompHeaderAccessor.create(StompCommand.SUBSCRIBE);
        accessor.setSessionId(socketSessionId);
        accessor.setSubscriptionId(subscriptionId);
        accessor.setDestination(destination);
        accessor.setSessionAttributes(attributesOf(identity));
        return MessageBuilder.createMessage(new byte[0], accessor.getMessageHeaders());
    }

    static Message<byte[]> subscribeWithoutId(String socketSessionId, SocketIdentity identity, String destination) {
        var accessor = StompHeaderAccessor.create(StompCommand.SUBSCRIBE);
        accessor.setSessionId(socketSessionId);
        accessor.setDestination(destination);
        accessor.setSessionAttributes(attributesOf(identity));
        return MessageBuilder.createMessage(new byte[0], accessor.getMessageHeaders());
    }

    static Message<byte[]> unsubscribeWithoutId(String socketSessionId, SocketIdentity identity) {
        var accessor = StompHeaderAccessor.create(StompCommand.UNSUBSCRIBE);
        accessor.setSessionId(socketSessionId);
        accessor.setSessionAttributes(attributesOf(identity));
        return MessageBuilder.createMessage(new byte[0], accessor.getMessageHeaders());
    }

    static Message<byte[]> unsubscribe(String socketSessionId, SocketIdentity identity, String subscriptionId) {
        var accessor = StompHeaderAccessor.create(StompCommand.UNSUBSCRIBE);
        accessor.setSessionId(socketSessionId);
        accessor.setSubscriptionId(subscriptionId);
        accessor.setSessionAttributes(attributesOf(identity));
        return MessageBuilder.createMessage(new byte[0], accessor.getMessageHeaders());
    }

    static Message<byte[]> send(String socketSessionId, SocketIdentity identity, String destination) {
        var accessor = StompHeaderAccessor.create(StompCommand.SEND);
        accessor.setSessionId(socketSessionId);
        accessor.setDestination(destination);
        accessor.setSessionAttributes(attributesOf(identity));
        return MessageBuilder.createMessage(new byte[0], accessor.getMessageHeaders());
    }

    private static HashMap<String, Object> attributesOf(SocketIdentity identity) {
        var attributes = new HashMap<String, Object>();
        attributes.put(SocketAttributes.IDENTITY, identity);
        return attributes;
    }
}
