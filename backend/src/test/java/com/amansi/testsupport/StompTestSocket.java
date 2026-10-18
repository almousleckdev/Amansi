package com.amansi.testsupport;

import org.springframework.messaging.converter.StringMessageConverter;
import org.springframework.messaging.simp.stomp.StompCommand;
import org.springframework.messaging.simp.stomp.StompFrameHandler;
import org.springframework.messaging.simp.stomp.StompHeaders;
import org.springframework.messaging.simp.stomp.StompSession;
import org.springframework.messaging.simp.stomp.StompSessionHandlerAdapter;
import org.springframework.web.socket.WebSocketHttpHeaders;
import org.springframework.web.socket.client.standard.StandardWebSocketClient;
import org.springframework.web.socket.messaging.WebSocketStompClient;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;

import java.lang.reflect.Type;
import java.time.Duration;
import java.util.Optional;
import java.util.concurrent.BlockingQueue;
import java.util.concurrent.LinkedBlockingQueue;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.concurrent.atomic.AtomicReference;

public final class StompTestSocket implements AutoCloseable {

    private final ObjectMapper mapper;
    private final WebSocketStompClient client = new WebSocketStompClient(new StandardWebSocketClient());
    private final BlockingQueue<JsonNode> events = new LinkedBlockingQueue<>();
    private final AtomicBoolean connected = new AtomicBoolean();
    private final AtomicBoolean refused = new AtomicBoolean();
    private final AtomicReference<StompSession> session = new AtomicReference<>();

    private StompTestSocket(ObjectMapper mapper) {
        this.mapper = mapper;
        client.setMessageConverter(new StringMessageConverter());
        client.setDefaultHeartbeat(new long[] {0, 0});
    }

    public static StompTestSocket connect(int port, String ticket, ObjectMapper mapper) throws Exception {
        var socket = attempt(port, ticket, mapper);
        if (!socket.connected.get()) {
            throw new AssertionError("the socket connection was refused");
        }
        return socket;
    }

    public static StompTestSocket attempt(int port, String ticket, ObjectMapper mapper) throws Exception {
        var socket = new StompTestSocket(mapper);
        var headers = new StompHeaders();
        if (ticket != null) {
            headers.add("ticket", ticket);
        }
        socket.client.connectAsync("ws://localhost:" + port + "/ws", new WebSocketHttpHeaders(), headers, socket.handler());
        socket.waitUntil(() -> socket.connected.get() || socket.refused.get(), Duration.ofSeconds(5));
        return socket;
    }

    private StompSessionHandlerAdapter handler() {
        return new StompSessionHandlerAdapter() {
            @Override
            public void afterConnected(StompSession connectedSession, StompHeaders connectedHeaders) {
                session.set(connectedSession);
                connected.set(true);
            }

            @Override
            public void handleFrame(StompHeaders headers, Object payload) {
                refused.set(true);
                connected.set(false);
            }

            @Override
            public void handleTransportError(StompSession failedSession, Throwable exception) {
                refused.set(true);
                connected.set(false);
            }

            @Override
            public void handleException(StompSession failedSession, StompCommand command, StompHeaders headers, byte[] payload, Throwable exception) {
                refused.set(true);
            }
        };
    }

    public boolean isConnected() {
        var current = session.get();
        return connected.get() && current != null && current.isConnected();
    }

    public void subscribe(String topic) {
        session.get().subscribe(topic, new StompFrameHandler() {
            @Override
            public Type getPayloadType(StompHeaders headers) {
                return String.class;
            }

            @Override
            public void handleFrame(StompHeaders headers, Object payload) {
                events.add(mapper.readTree((String) payload));
            }
        });
    }

    public void send(String destination) {
        session.get().send(destination, "");
    }

    public Optional<JsonNode> next(Duration timeout) throws InterruptedException {
        return Optional.ofNullable(events.poll(timeout.toMillis(), TimeUnit.MILLISECONDS));
    }

    public Optional<JsonNode> nextOfType(String type, Duration timeout) throws InterruptedException {
        var deadline = System.nanoTime() + timeout.toNanos();
        while (System.nanoTime() < deadline) {
            var remaining = Duration.ofNanos(Math.max(deadline - System.nanoTime(), 0));
            var event = next(remaining);
            if (event.isPresent() && type.equals(event.get().get("type").asText())) {
                return event;
            }
        }
        return Optional.empty();
    }

    public boolean receivesNothingOfType(String type, Duration quietPeriod) throws InterruptedException {
        return nextOfType(type, quietPeriod).isEmpty();
    }

    public void awaitClosed(Duration timeout) {
        waitUntil(() -> !isConnected(), timeout);
    }

    private void waitUntil(java.util.function.BooleanSupplier condition, Duration timeout) {
        var deadline = System.nanoTime() + timeout.toNanos();
        while (!condition.getAsBoolean() && System.nanoTime() < deadline) {
            try {
                Thread.sleep(50);
            } catch (InterruptedException interrupted) {
                Thread.currentThread().interrupt();
                return;
            }
        }
    }

    @Override
    public void close() {
        var current = session.get();
        if (current != null && current.isConnected()) {
            current.disconnect();
        }
        client.stop();
    }
}
